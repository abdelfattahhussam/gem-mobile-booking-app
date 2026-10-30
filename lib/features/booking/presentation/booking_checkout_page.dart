import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/router/app_router.dart';
import '../models/booking_models.dart';
import '../services/booking_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import 'widgets/admission_header.dart';
import 'widgets/booking_price_bar.dart';
import 'widgets/booking_slot_fields.dart';
import 'widgets/important_information_card.dart';
import 'widgets/ticket_category_tile.dart';

/// GEM admission-ticket booking screen.
///
/// The state machine (catalog -> quote -> hold -> Paymob checkout -> payment
/// status -> confirmed ticket) is preserved from the previous implementation;
/// only the presentation follows the new admission-ticket design.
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
  String? _selectedDate; // slot date string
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

  // ------------------------------------------------------------------
  // Data loading
  // ------------------------------------------------------------------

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
        _selectedDate = null;
        _selectedSlot = null;
        _ticketQuantities.clear();
        for (final t in catalog.ticketTypes) {
          _ticketQuantities[t.id] = 0;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _catalogError = e.toString();
        _isLoadingCatalog = false;
      });
    }
  }

  // ------------------------------------------------------------------
  // Navigation
  // ------------------------------------------------------------------

  /// Returns to Home whether the screen was opened from the Booking tab
  /// (shell branch, no back stack) or pushed from Home (`/booking/checkout`).
  void _goBackToHome() {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(RoutePaths.home);
    }
  }

  // ------------------------------------------------------------------
  // Derived selection state
  // ------------------------------------------------------------------

  int get _totalVisitorCount {
    return _ticketQuantities.values.fold(0, (sum, q) => sum + q);
  }

  List<Map<String, dynamic>> get _selectedItems {
    return _ticketQuantities.entries
        .where((entry) => entry.value > 0)
        .map((entry) => {'ticketTypeId': entry.key, 'quantity': entry.value})
        .toList();
  }

  /// Estimated total from catalog prices; the server quote on hold
  /// creation remains the authoritative amount.
  String get _estimatedTotalLabel {
    final catalog = _catalog;
    if (catalog == null) return '0 EGP';
    var totalPiasters = 0;
    for (final ticket in catalog.ticketTypes) {
      totalPiasters +=
          (_ticketQuantities[ticket.id] ?? 0) * ticket.pricePiasters;
    }
    final currency = catalog.ticketTypes.isNotEmpty
        ? catalog.ticketTypes.first.currency
        : 'EGP';
    return '${(totalPiasters / 100.0).toStringAsFixed(0)} $currency';
  }

  /// Distinct slot dates, in catalog order.
  List<String> get _availableDates {
    final dates = <String>[];
    for (final slot in _catalog?.slots ?? const <VisitSlot>[]) {
      if (!dates.contains(slot.date)) {
        dates.add(slot.date);
      }
    }
    return dates;
  }

  List<VisitSlot> get _slotsForSelectedDate {
    final date = _selectedDate;
    if (date == null) return const [];
    return (_catalog?.slots ?? const <VisitSlot>[])
        .where((slot) => slot.date == date)
        .toList();
  }

  /// Per-type quantity cap derived from the selected slot capacity.
  int? get _quantityLimit => _selectedSlot?.remaining;

  bool get _hasActiveHold =>
      _hold != null &&
      _remainingHoldTime > Duration.zero &&
      _paymentStatus?.isConfirmed != true;

  bool get _isConfirmed => _paymentStatus?.isConfirmed == true;

  // ------------------------------------------------------------------
  // Selection handlers
  // ------------------------------------------------------------------

  void _selectDate(String date) {
    setState(() {
      _selectedDate = date;
      // Drop the chosen slot if it doesn't belong to the new date; the
      // hold flow always re-validates against the server anyway.
      if (_selectedSlot != null && _selectedSlot!.date != date) {
        _selectedSlot = null;
      }
      _actionError = null;
    });
  }

  void _selectSlot(VisitSlot slot) {
    setState(() {
      _selectedSlot = slot;
      _actionError = null;
    });
  }

  void _incrementQuantity(TicketType ticket) {
    if (_hold != null) return;
    final current = _ticketQuantities[ticket.id] ?? 0;
    final limit = _selectedSlot?.remaining;
    // Respect the selected slot's remaining capacity across all types.
    if (limit != null && _totalVisitorCount >= limit) return;
    setState(() {
      _ticketQuantities[ticket.id] = current + 1;
      _actionError = null;
    });
  }

  void _decrementQuantity(TicketType ticket) {
    if (_hold != null) return;
    final current = _ticketQuantities[ticket.id] ?? 0;
    if (current <= 0) return;
    setState(() {
      _ticketQuantities[ticket.id] = current - 1;
      _actionError = null;
    });
  }

  // ------------------------------------------------------------------
  // Hold countdown
  // ------------------------------------------------------------------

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

  // ------------------------------------------------------------------
  // Booking flow (unchanged logic)
  // ------------------------------------------------------------------

  Future<void> _createBookingHold() async {
    final l10n = AppLocalizations.of(context)!;
    if (_selectedSlot == null) {
      setState(() => _actionError = l10n.bookingErrorSelectSlot);
      return;
    }
    if (_totalVisitorCount <= 0) {
      setState(() => _actionError = l10n.bookingErrorSelectTicket);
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
        _actionError = e.toString();
        _isProcessing = false;
      });
    }
  }

  Future<void> _initiatePaymobPayment() async {
    final l10n = AppLocalizations.of(context)!;
    if (_hold == null) return;

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty || email.isEmpty || phone.isEmpty) {
      setState(() => _actionError = l10n.bookingErrorBilling);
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
        _actionError = e.toString();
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
          _actionError = e.toString();
          _isProcessing = false;
        });
      }
    }
  }

  void _resetForNewBooking() {
    setState(() {
      _hold = null;
      _paymentAttempt = null;
      _paymentStatus = null;
      _quote = null;
      _remainingHoldTime = Duration.zero;
      _actionError = null;
    });
  }

  // ------------------------------------------------------------------
  // Build
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildPatternBackground(),
          SafeArea(
            child: _isLoadingCatalog
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : _catalogError != null
                    ? _buildCatalogError()
                    : _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildPatternBackground() {
    final scale = MediaQuery.sizeOf(context).width / AppDimens.designWidth;
    return Positioned(
      left: -279 * scale,
      top: -11 * scale,
      width: 844 * scale,
      height: 844 * scale,
      child: IgnorePointer(
        child: Opacity(
          opacity: 0.035,
          child: Image.asset(
            'assets/images/gem_background_pattern.png',
            fit: BoxFit.fill,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }

  Widget _buildCatalogError() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.error,
              size: 44,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.bookingLoadFailed,
              style: AppTextStyles.subtitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _loadCatalog,
              child: Text(l10n.bookingRetry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.screenHorizontalPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                AdmissionHeader(onBack: _goBackToHome),
                const SizedBox(height: 24),
                if (_isConfirmed)
                  _buildConfirmedTicketCard()
                else if (_hold != null)
                  _buildCheckoutContent()
                else ...[
                  _SectionTitle(l10n.bookingSelectTickets),
                  const SizedBox(height: 12),
                  ..._buildCategoryTiles(),
                  const SizedBox(height: 24),
                  _SectionTitle(l10n.bookingSelectDateTime),
                  const SizedBox(height: 12),
                  _buildSlotFields(),
                  const SizedBox(height: 20),
                  _SectionTitle(l10n.bookingImportantInformation),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const ImportantInformationCard(),
                  ),
                  if (_actionError != null) ...[
                    const SizedBox(height: 12),
                    _ErrorBanner(message: _actionError!),
                  ],
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        // Pinned price bar only in the selection phase.
        if (!_isConfirmed && _hold == null)
          BookingPriceBar(
            priceLabel: _estimatedTotalLabel,
            buttonLabel: _isProcessing
                ? l10n.bookingProcessingHold
                : l10n.bookingContinue,
            enabled: _totalVisitorCount > 0 && _selectedSlot != null,
            isProcessing: _isProcessing,
            onPressed: _createBookingHold,
          ),
      ],
    );
  }

  List<Widget> _buildCategoryTiles() {
    final l10n = AppLocalizations.of(context)!;
    if ((_catalog?.ticketTypes ?? const <TicketType>[]).isEmpty) {
      return [
        Text(
          l10n.bookingNoSlots,
          style: AppTextStyles.fieldPlaceholder,
        ),
      ];
    }

    // Design shows exactly three visible groups. Backend categories are
    // bucketed (raw values never shown); no ticket type is dropped and
    // prices/ids stay untouched.
    final egyptians = <TicketType>[];
    final arabs = <TicketType>[];
    final expatriates = <TicketType>[];
    for (final ticket in _catalog?.ticketTypes ?? const <TicketType>[]) {
      switch (_categoryGroupIndex(ticket.nationalityCategory)) {
        case 0:
          egyptians.add(ticket);
        case 1:
          arabs.add(ticket);
        default:
          expatriates.add(ticket);
      }
    }

    final groups = <(String, List<TicketType>)>[
      if (egyptians.isNotEmpty) (l10n.bookingCategoryEgyptians, egyptians),
      if (arabs.isNotEmpty) (l10n.bookingCategoryArabs, arabs),
      if (expatriates.isNotEmpty)
        (l10n.bookingCategoryExpatriates, expatriates),
    ];
    if (groups.isEmpty) {
      return [
        Text(
          l10n.bookingNoSlots,
          style: AppTextStyles.fieldPlaceholder,
        ),
      ];
    }
    return [
      for (var index = 0; index < groups.length; index++)
        Padding(
          padding: EdgeInsets.only(
            bottom: index == groups.length - 1 ? 0 : 12,
          ),
          child: TicketCategoryTile(
            title: groups[index].$1,
            ticketTypes: groups[index].$2,
            quantities: _ticketQuantities,
            maxQuantity: _quantityLimit,
            onIncrement: _incrementQuantity,
            onDecrement: _decrementQuantity,
            initiallyExpanded: index == 0,
          ),
        ),
    ];
  }

  int _categoryGroupIndex(String category) {
    final key = category.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    if (key.startsWith('egypt')) return 0;
    // Expatriates / foreign residents form the third group.
    if (key.startsWith('expat') || key.startsWith('foreign')) return 2;
    // Arabs, "Other" and any future/unknown category fall into the
    // "Arabs or other nationalities" bucket.
    return 1;
  }

  Widget _buildSlotFields() {
    final l10n = AppLocalizations.of(context)!;
    final timeSlots = _availableTimeSlots;

    if ((_catalog?.slots ?? const <VisitSlot>[]).isEmpty) {
      return Text(
        l10n.bookingNoSlots,
        style: AppTextStyles.fieldPlaceholder,
      );
    }

    return Row(
      children: [
        Expanded(
          child: BookingSlotField(
            label: l10n.bookingSelectDate,
            icon: Icons.calendar_month_outlined,
            value: _selectedDate,
            enabled: !_hasActiveHold && _availableDates.isNotEmpty,
            options: const [],
            calendarDateKeys: _availableDates.toSet(),
            onSelected: (option) => _selectDate(option.id),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: BookingSlotField(
            label: l10n.bookingSelectTime,
            icon: Icons.access_time_rounded,
            value: _selectedSlot?.timeLabel,
            enabled: !_hasActiveHold && timeSlots.isNotEmpty,
            useTimePopup: true,
            options: [
              for (final slot in timeSlots)
                SlotOption(id: slot.id, title: slot.timeLabel),
            ],
            onSelected: (option) {
              final match = _slotsForSelectedDate
                  .where((s) => s.id == option.id)
                  .toList();
              if (match.isNotEmpty) _selectSlot(match.first);
            },
          ),
        ),
      ],
    );
  }

  /// Time options for the popup: catalog slots of the selected date with
  /// free capacity, excluding past times when the visit date is today.
  List<VisitSlot> get _availableTimeSlots {
    final slots = _slotsForSelectedDate;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final visitDate = DateTime.tryParse(_selectedDate ?? '');
    final isToday = visitDate != null &&
        DateTime(visitDate.year, visitDate.month, visitDate.day) == today;

    return slots.where((slot) {
      if (slot.remaining <= 0) return false;
      if (isToday) {
        final startTime = _parseSlotTime(slot.startTime, day: visitDate);
        if (startTime != null && startTime.isBefore(now)) return false;
      }
      return true;
    }).toList();
  }

  /// Best-effort "HH[:MM] AM/PM" parser for raw slot start times; returns
  /// null and keeps the option visible when the backend format is unknown.
  DateTime? _parseSlotTime(String raw, {required DateTime? day}) {
    final match =
        RegExp(r'(\d{1,2}):(\d{2})(?:\s*(AM|PM))?', caseSensitive: false)
            .firstMatch(raw.trim());
    if (match == null) return null;
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final meridiem = match.group(3)?.toUpperCase();
    if (meridiem == 'PM' && hour < 12) {
      hour += 12;
    } else if (meridiem == 'AM' && hour == 12) {
      hour = 0;
    }
    if (hour > 23) return null;
    final base = day ?? DateTime.now();
    return DateTime(base.year, base.month, base.day, hour, minute);
  }

  // ------------------------------------------------------------------
  // Checkout phase (quote/hold/billing/payment) - logic unchanged
  // ------------------------------------------------------------------

  Widget _buildCheckoutContent() {
    final l10n = AppLocalizations.of(context)!;
    final isHoldExpired = _hold != null && _remainingHoldTime == Duration.zero;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHoldSummaryCard(isHoldExpired: isHoldExpired),
        const SizedBox(height: 16),
        _buildBillingSection(),
        const SizedBox(height: 16),
        if (_paymentAttempt != null) _buildPaymentAttemptCard(),
        if (_paymentStatus != null && !_paymentStatus!.isConfirmed)
          _buildUnconfirmedStatusCard(),
        if (_actionError != null) ...[
          const SizedBox(height: 12),
          _ErrorBanner(message: _actionError!),
        ],
        const SizedBox(height: 16),
        if (!isHoldExpired && _paymentAttempt == null)
          _FlowCtaButton(
            label: _isProcessing
                ? l10n.bookingConnectingPaymob
                : l10n.bookingPayWithPaymob,
            background: const Color(0xFF00A859),
            isProcessing: _isProcessing,
            onPressed: _initiatePaymobPayment,
          ),
        if (isHoldExpired && _paymentAttempt == null)
          _FlowCtaButton(
            label: _isProcessing
                ? l10n.bookingProcessingHold
                : l10n.bookingRecreateHold,
            background: AppColors.primary,
            isProcessing: _isProcessing,
            onPressed: _createBookingHold,
          ),
      ],
    );
  }

  Widget _buildHoldSummaryCard({required bool isHoldExpired}) {
    final l10n = AppLocalizations.of(context)!;
    final minutes = _remainingHoldTime.inMinutes;
    final seconds = _remainingHoldTime.inSeconds % 60;
    final timeStr =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHoldExpired ? AppColors.error : AppColors.inputBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.bookingTransactionTitle,
                style: AppTextStyles.fieldLabel.copyWith(fontSize: 16),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isHoldExpired ? AppColors.error : AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isHoldExpired
                      ? l10n.bookingHoldExpiredChip
                      : l10n.bookingTimeLeft(timeStr),
                  style: AppTextStyles.fieldLabel.copyWith(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${l10n.ticketReference}: ${_hold!.bookingId}',
            style: AppTextStyles.fieldText,
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.ticketTotal}: ${_hold!.totalEgp.toStringAsFixed(2)} ${_hold!.currency}',
            style: AppTextStyles.fieldLabel.copyWith(
              color: AppColors.primary,
              fontSize: 15,
              letterSpacing: 0,
            ),
          ),
          if (_quote != null) ...[
            const Divider(),
            ..._quote!.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.quantity}x ${item.nameEn.isNotEmpty ? item.nameEn : item.nameAr}',
                        style: AppTextStyles.fieldText.copyWith(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      '${(item.lineTotalPiasters / 100.0).toStringAsFixed(2)} EGP',
                      style: AppTextStyles.fieldText.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (isHoldExpired) ...[
            const SizedBox(height: 8),
            Text(
              l10n.bookingHoldTimedOut,
              style: AppTextStyles.errorText,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBillingSection() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.bookingBillingTitle,
            style: AppTextStyles.fieldLabel.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  label: l10n.bookingFirstName,
                  controller: _firstNameController,
                  enabled: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppTextField(
                  label: l10n.bookingLastName,
                  controller: _lastNameController,
                  enabled: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.emailLabel,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            enabled: true,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.phoneLabel,
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            enabled: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentAttemptCard() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.bookingAttemptId(_paymentAttempt!.paymentAttemptId),
            style: AppTextStyles.fieldText.copyWith(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
            ),
            onPressed: () => _openCheckoutUrl(_paymentAttempt!.checkoutUrl),
            icon: const Icon(Icons.open_in_browser, size: 18),
            label: Text(l10n.bookingReopenCheckout),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textMain,
              side: const BorderSide(color: AppColors.inputBorder),
            ),
            onPressed: _isProcessing ? null : () => _checkPaymentStatus(),
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(l10n.bookingVerifyStatus),
          ),
        ],
      ),
    );
  }

  Widget _buildUnconfirmedStatusCard() {
    final status = _paymentStatus!;
    final l10n = AppLocalizations.of(context)!;

    String title = l10n.bookingPaymentPendingTitle;
    String message = l10n.bookingPaymentPendingBody;
    var accent = AppColors.primary;

    if (status.isFailed) {
      title = l10n.bookingPaymentFailedTitle;
      message = status.error ?? l10n.bookingPaymentFailedBody;
      accent = AppColors.error;
    } else if (status.isExpired) {
      title = l10n.bookingReservationExpiredTitle;
      message = l10n.bookingReservationExpiredBody;
      accent = AppColors.error;
    }

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.fieldLabel.copyWith(color: accent, fontSize: 15),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: AppTextStyles.fieldText.copyWith(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // Confirmed ticket
  // ------------------------------------------------------------------

  Widget _buildConfirmedTicketCard() {
    final l10n = AppLocalizations.of(context)!;
    final status = _paymentStatus!;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF12B76A), size: 54),
          const SizedBox(height: 12),
          Text(
            l10n.bookingConfirmedTitle,
            style: AppTextStyles.authTitle.copyWith(color: AppColors.textMain),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.bookingConfirmedSubtitle,
            style: AppTextStyles.fieldPlaceholder.copyWith(
              color: AppColors.titleBrown,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          // Server-verified QR code
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: QrImageView(
              data: status.ticketToken ?? '',
              version: QrVersions.auto,
              size: 200.0,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${l10n.ticketTotal}: ${status.amountEgp.toStringAsFixed(2)} ${status.currency}',
            style: AppTextStyles.fieldText.copyWith(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.bookingQrHint,
            textAlign: TextAlign.center,
            style: AppTextStyles.fieldPlaceholder.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _resetForNewBooking,
              child: Text(
                l10n.bookingBookAnother,
                style: AppTextStyles.buttonText.copyWith(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Small private page widgets
// =====================================================================

/// Section heading ("Select tickets", ...).
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.fieldLabel.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/// Inline error banner.
class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error),
      ),
      child: Text(
        message,
        style: AppTextStyles.errorText,
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Full-width flow CTA reused by the checkout phase (Paymob payment,
/// hold re-creation) so styling stays in one place.
class _FlowCtaButton extends StatelessWidget {
  const _FlowCtaButton({
    required this.label,
    required this.background,
    required this.isProcessing,
    required this.onPressed,
  });

  final String label;
  final Color background;
  final bool isProcessing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: Colors.white,
          disabledBackgroundColor: background.withValues(alpha: 0.4),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: isProcessing ? null : onPressed,
        child: isProcessing
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.buttonText,
              ),
      ),
    );
  }
}
