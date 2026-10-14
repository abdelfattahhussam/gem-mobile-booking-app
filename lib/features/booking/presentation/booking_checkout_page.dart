import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/booking_models.dart';
import '../services/booking_api_service.dart';

class BookingCheckoutPage extends StatefulWidget {
  final BookingApiService apiService;

  const BookingCheckoutPage({super.key, required this.apiService});

  @override
  State<BookingCheckoutPage> createState() => _BookingCheckoutPageState();
}

class _BookingCheckoutPageState extends State<BookingCheckoutPage>
    with WidgetsBindingObserver {
  // Catalog & selection
  bool _isLoadingCatalog = true;
  String? _catalogError;
  CatalogData? _catalog;
  VisitSlot? _selectedSlot;
  final Map<String, int> _ticketQuantities = {};

  // Customer billing details
  final _firstNameController = TextEditingController(text: 'Ahmed');
  final _lastNameController = TextEditingController(text: 'Hassan');
  final _emailController = TextEditingController(text: 'ahmed.test@example.com');
  final _phoneController = TextEditingController(text: '+201012345678');

  // Flow State
  bool _isProcessing = false;
  String? _actionError;
  QuoteResult? _quote;
  HoldResult? _hold;
  PaymentInitiateResult? _paymentAttempt;
  PaymentStatusResult? _paymentStatus;

  // Countdown timer for hold
  Timer? _countdownTimer;
  Duration _remainingHoldTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadCatalog();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Customer might have returned from Paymob browser redirect
      if (_paymentAttempt != null &&
          (_paymentStatus == null || !_paymentStatus!.isConfirmed)) {
        _checkPaymentStatus(autoCheck: true);
      }
    }
  }

  Future<void> _loadCatalog() async {
    setState(() {
      _isLoadingCatalog = true;
      _catalogError = null;
    });

    try {
      final catalog = await widget.apiService.fetchCatalog();
      if (!mounted) return;
      setState(() {
        _catalog = catalog;
        _isLoadingCatalog = false;
        if (catalog.slots.isNotEmpty) {
          _selectedSlot = catalog.slots.first;
        }
        for (final t in catalog.ticketTypes) {
          _ticketQuantities[t.id] = 0;
        }
        if (catalog.ticketTypes.isNotEmpty) {
          _ticketQuantities[catalog.ticketTypes.first.id] = 1;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _catalogError = 'Failed to load catalog: $e';
        _isLoadingCatalog = false;
      });
    }
  }

  int get _totalVisitorCount {
    return _ticketQuantities.values.fold(0, (sum, q) => sum + q);
  }

  List<Map<String, dynamic>> get _selectedItems {
    return _ticketQuantities.entries
        .where((entry) => entry.value > 0)
        .map((entry) => {'ticketTypeId': entry.key, 'quantity': entry.value})
        .toList();
  }

  void _startHoldTimer(DateTime expiresAt) {
    _countdownTimer?.cancel();
    _updateRemainingTime(expiresAt);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateRemainingTime(expiresAt);
    });
  }

  void _updateRemainingTime(DateTime expiresAt) {
    final diff = expiresAt.difference(DateTime.now());
    if (!mounted) return;
    if (diff.isNegative) {
      _countdownTimer?.cancel();
      setState(() {
        _remainingHoldTime = Duration.zero;
      });
    } else {
      setState(() {
        _remainingHoldTime = diff;
      });
    }
  }

  Future<void> _createBookingHold() async {
    if (_selectedSlot == null) {
      setState(() => _actionError = 'Please select a visit slot.');
      return;
    }
    if (_totalVisitorCount <= 0) {
      setState(() => _actionError = 'Please select at least 1 ticket.');
      return;
    }

    setState(() {
      _isProcessing = true;
      _actionError = null;
    });

    try {
      // 1. Get Quote
      final quote = await widget.apiService.getQuote(
        slotId: _selectedSlot!.id,
        items: _selectedItems,
      );

      // 2. Create Hold
      final slotKeyPart =
          _selectedSlot!.id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      var idempotencyKey =
          'hold-${DateTime.now().millisecondsSinceEpoch}-$slotKeyPart';
      if (idempotencyKey.length > 64) {
        idempotencyKey = idempotencyKey.substring(0, 64);
      }
      final hold = await widget.apiService.createHold(
        slotId: _selectedSlot!.id,
        items: _selectedItems,
        idempotencyKey: idempotencyKey,
      );

      if (!mounted) return;
      setState(() {
        _quote = quote;
        _hold = hold;
        _paymentAttempt = null;
        _paymentStatus = null;
        _isProcessing = false;
      });

      _startHoldTimer(hold.expiresDateTime);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _actionError = 'Failed to hold booking: $e';
        _isProcessing = false;
      });
    }
  }

  Future<void> _initiatePaymobPayment() async {
    if (_hold == null) return;

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty || email.isEmpty || phone.isEmpty) {
      setState(
        () => _actionError = 'Please fill all required billing fields.',
      );
      return;
    }

    setState(() {
      _isProcessing = true;
      _actionError = null;
    });

    try {
      final billing = CustomerBilling(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phoneNumber: phone,
      );

      final idempotencyKey =
          'pay-${_hold!.bookingId}-${DateTime.now().millisecondsSinceEpoch}';

      final attempt = await widget.apiService.initiatePaymobPayment(
        bookingId: _hold!.bookingId,
        billingData: billing,
        idempotencyKey: idempotencyKey,
      );

      if (!mounted) return;
      setState(() {
        _paymentAttempt = attempt;
        _isProcessing = false;
      });

      // Automatically launch checkout URL
      await _openCheckoutUrl(attempt.checkoutUrl);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _actionError = 'Payment initiation failed: $e';
        _isProcessing = false;
      });
    }
  }

  Future<void> _openCheckoutUrl(String checkoutUrl) async {
    try {
      final uri = Uri.parse(checkoutUrl);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        setState(() {
          _actionError = 'Could not automatically open browser. Tap button below.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _actionError = 'Launch error: $e';
        });
      }
    }
  }

  Future<void> _checkPaymentStatus({bool autoCheck = false}) async {
    if (_paymentAttempt == null) return;

    if (!autoCheck) {
      setState(() {
        _isProcessing = true;
        _actionError = null;
      });
    }

    try {
      final status = await widget.apiService.getPaymentStatus(
        _paymentAttempt!.paymentAttemptId,
      );

      if (!mounted) return;
      setState(() {
        _paymentStatus = status;
        if (!autoCheck) _isProcessing = false;
      });

      if (status.isConfirmed) {
        _countdownTimer?.cancel();
      }
    } catch (e) {
      if (!mounted) return;
      if (!autoCheck) {
        setState(() {
          _actionError = 'Failed to verify payment status: $e';
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GEM Ticket Booking'),
        backgroundColor: const Color(0xFF1B2230),
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFF0F141C),
      body: _isLoadingCatalog
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD4AF37)),
            )
          : _catalogError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.redAccent,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _catalogError!,
                          style: const TextStyle(color: Colors.white70),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadCatalog,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeaderCard(),
                      const SizedBox(height: 20),
                      if (_paymentStatus?.isConfirmed == true)
                        _buildConfirmedTicketCard()
                      else ...[
                        _buildSlotSelectionCard(),
                        const SizedBox(height: 20),
                        _buildTicketSelectionCard(),
                        const SizedBox(height: 20),
                        _buildBillingCard(),
                        const SizedBox(height: 20),
                        if (_hold != null) _buildHoldStatusCard(),
                        if (_paymentAttempt != null) _buildPaymentAttemptCard(),
                        if (_paymentStatus != null &&
                            !_paymentStatus!.isConfirmed)
                          _buildUnconfirmedStatusCard(),
                        const SizedBox(height: 24),
                        if (_actionError != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.redAccent),
                            ),
                            child: Text(
                              _actionError!,
                              style: const TextStyle(color: Colors.redAccent),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        _buildActionButtons(),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2230),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.museum_outlined,
              color: Color(0xFFD4AF37),
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Grand Egyptian Museum',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Official Booking & Paymob Checkout',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotSelectionCard() {
    final slots = _catalog?.slots ?? [];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2230),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.calendar_today, color: Color(0xFFD4AF37), size: 18),
              SizedBox(width: 8),
              Text(
                '1. Select Visit Slot',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (slots.isEmpty)
            const Text(
              'No upcoming slots available at this moment.',
              style: TextStyle(color: Colors.white60),
            )
          else
            DropdownButtonFormField<VisitSlot>(
              initialValue: _selectedSlot,
              dropdownColor: const Color(0xFF242C3D),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                filled: true,
                fillColor: Color(0xFF141923),
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              items: slots.map((slot) {
                return DropdownMenuItem<VisitSlot>(
                  value: slot,
                  child: Text(
                    '${slot.date} (${slot.timeLabel}) - ${slot.remaining} left',
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              }).toList(),
              onChanged: _hold != null
                  ? null
                  : (val) {
                      setState(() {
                        _selectedSlot = val;
                      });
                    },
            ),
        ],
      ),
    );
  }

  Widget _buildTicketSelectionCard() {
    final ticketTypes = _catalog?.ticketTypes ?? [];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2230),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.confirmation_num_outlined,
                color: Color(0xFFD4AF37),
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                '2. Select Tickets',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...ticketTypes.map((ticket) {
            final quantity = _ticketQuantities[ticket.id] ?? 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF141923),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ticket.nameEn.isNotEmpty
                              ? ticket.nameEn
                              : ticket.nameAr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${ticket.priceEgp.toStringAsFixed(2)} EGP',
                          style: const TextStyle(
                            color: Color(0xFFD4AF37),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: Colors.white60,
                    ),
                    onPressed: (_hold != null || quantity <= 0)
                        ? null
                        : () {
                            setState(() {
                              _ticketQuantities[ticket.id] = quantity - 1;
                            });
                          },
                  ),
                  Text(
                    '$quantity',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: Color(0xFFD4AF37),
                    ),
                    onPressed: _hold != null
                        ? null
                        : () {
                            setState(() {
                              _ticketQuantities[ticket.id] = quantity + 1;
                            });
                          },
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBillingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2230),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.person_outline, color: Color(0xFFD4AF37), size: 18),
              SizedBox(width: 8),
              Text(
                '3. Visitor Billing Information',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _firstNameController,
                  enabled: _hold == null,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'First Name',
                    labelStyle: TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Color(0xFF141923),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _lastNameController,
                  enabled: _hold == null,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Last Name',
                    labelStyle: TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Color(0xFF141923),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _emailController,
            enabled: _hold == null,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Email Address',
              labelStyle: TextStyle(color: Colors.white70),
              filled: true,
              fillColor: Color(0xFF141923),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phoneController,
            enabled: _hold == null,
            keyboardType: TextInputType.phone,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Phone Number (e.g. +2010...)',
              labelStyle: TextStyle(color: Colors.white70),
              filled: true,
              fillColor: Color(0xFF141923),
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHoldStatusCard() {
    final minutes = _remainingHoldTime.inMinutes;
    final seconds = _remainingHoldTime.inSeconds % 60;
    final timeStr =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    final isExpired = _remainingHoldTime == Duration.zero;

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isExpired
            ? Colors.red.withValues(alpha: 0.15)
            : const Color(0xFF1B2230),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isExpired ? Colors.redAccent : const Color(0xFFD4AF37),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Hold Status',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isExpired ? Colors.red : const Color(0xFFD4AF37),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isExpired ? 'EXPIRED' : 'Time Left: $timeStr',
                  style: TextStyle(
                    color: isExpired ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Booking Reference: ${_hold!.bookingId}',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            'Total Amount: ${_hold!.totalEgp.toStringAsFixed(2)} EGP',
            style: const TextStyle(
              color: Color(0xFFD4AF37),
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          if (_quote != null) ...[
            const SizedBox(height: 8),
            const Divider(color: Colors.white24),
            ..._quote!.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${item.quantity}x ${item.nameEn.isNotEmpty ? item.nameEn : item.nameAr}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    Text(
                      '${(item.lineTotalPiasters / 100.0).toStringAsFixed(2)} EGP',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (isExpired) ...[
            const SizedBox(height: 8),
            const Text(
              'Your hold has timed out. Please create a new booking hold to proceed with payment.',
              style: TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentAttemptCard() {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2230),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.payment, color: Color(0xFFD4AF37), size: 20),
              SizedBox(width: 8),
              Text(
                'Paymob Hosted Checkout',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Payment Attempt ID: ${_paymentAttempt!.paymentAttemptId}',
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2C3E50),
              foregroundColor: Colors.white,
            ),
            onPressed: () => _openCheckoutUrl(_paymentAttempt!.checkoutUrl),
            icon: const Icon(Icons.open_in_browser),
            label: const Text('Re-open Paymob Checkout Page'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFD4AF37),
              side: const BorderSide(color: Color(0xFFD4AF37)),
            ),
            onPressed: _isProcessing ? null : () => _checkPaymentStatus(),
            icon: const Icon(Icons.refresh),
            label: const Text('Verify Payment Status'),
          ),
        ],
      ),
    );
  }

  Widget _buildUnconfirmedStatusCard() {
    final status = _paymentStatus!;

    Color cardColor = Colors.orange.withValues(alpha: 0.15);
    Color borderColor = Colors.orangeAccent;
    String title = 'Payment Pending Verification';
    String message =
        'Waiting for Paymob callback verification. If you completed payment, please tap "Verify Payment Status".';

    if (status.isFailed) {
      cardColor = Colors.red.withValues(alpha: 0.15);
      borderColor = Colors.redAccent;
      title = 'Payment Failed';
      message = status.error ??
          'The transaction was rejected or failed. Please try again.';
    } else if (status.isExpired) {
      cardColor = Colors.red.withValues(alpha: 0.15);
      borderColor = Colors.redAccent;
      title = 'Reservation Expired';
      message =
          'The hold timed out before payment verification was completed. No ticket was issued.';
    }

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: borderColor,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildConfirmedTicketCard() {
    final status = _paymentStatus!;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2230),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD4AF37), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, color: Colors.greenAccent, size: 54),
          const SizedBox(height: 12),
          const Text(
            'Booking Confirmed!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Grand Egyptian Museum - Official Entrance Ticket',
            style: TextStyle(color: Colors.white70, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          // Verified QR Code
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: QrImageView(
              data: status.ticketToken ?? '',
              version: QrVersions.auto,
              size: 200.0,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Booking Reference: ${status.bookingId}',
            style: const TextStyle(
              color: Color(0xFFD4AF37),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Amount Paid: ${status.amountEgp.toStringAsFixed(2)} ${status.currency}',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 16),
          const Text(
            'Present this server-verified QR code at the GEM turnstiles for entry.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4AF37),
              foregroundColor: Colors.black,
            ),
            onPressed: () {
              setState(() {
                _hold = null;
                _paymentAttempt = null;
                _paymentStatus = null;
                _quote = null;
              });
            },
            child: const Text('Book Another Ticket'),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    final isHoldExpired = _remainingHoldTime == Duration.zero && _hold != null;

    if (_hold == null || isHoldExpired) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFD4AF37),
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: _isProcessing ? null : _createBookingHold,
        child: Text(
          _isProcessing
              ? 'Processing Hold...'
              : (isHoldExpired ? 'Re-create Hold' : 'Review & Lock Hold'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      );
    }

    if (_paymentAttempt == null) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00A859), // Paymob green
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: _isProcessing ? null : _initiatePaymobPayment,
        child: Text(
          _isProcessing ? 'Connecting to Paymob...' : 'Pay with Paymob (Test)',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
