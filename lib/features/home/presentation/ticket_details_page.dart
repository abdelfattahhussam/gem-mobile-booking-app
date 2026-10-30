import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/visit_date_formatter.dart';
import '../../booking/services/booking_api_service.dart';
import '../data/gem_content.dart';
import '../data/user_ticket.dart';
import '../data/user_tickets_repository.dart';
import '../../../l10n/app_localizations.dart';

/// Details of a single real ticket of the signed-in user.
///
/// The ticket data comes from the Worker/D1 repository; the supplied
/// admission ticket artwork is only the visual template and is never
/// treated as proof of a purchase on its own.
///
/// The booking reference (UUID) is intentionally not displayed: it stays
/// an internal identifier in the models and backend only.
class TicketDetailsPage extends StatefulWidget {
  const TicketDetailsPage({
    super.key,
    this.ticket,
    this.ticketId,
    this.bookingApiService,
  });

  /// The ticket itself when it was passed through the router.
  final UserTicket? ticket;

  /// Identifier used to look the ticket up when no data was passed.
  final String? ticketId;

  /// Override for the cancel API (tests inject a fake service).
  final BookingApiService? bookingApiService;

  @override
  State<TicketDetailsPage> createState() => _TicketDetailsPageState();
}

class _TicketDetailsPageState extends State<TicketDetailsPage> {
  Future<UserTicket?>? _lookup;
  bool _cancelling = false;

  @override
  void initState() {
    super.initState();
    if (widget.ticket == null) _lookup = _findTicket();
  }

  Future<UserTicket?> _findTicket() async {
    final id = widget.ticketId;
    if (id == null || id.isEmpty) return null;
    try {
      final tickets = await loadUserTickets();
      for (final ticket in tickets) {
        if (ticket.id == id) return ticket;
      }
    } catch (_) {
      // Falls through to the localized "not found" message.
    }
    return null;
  }

  Future<void> _cancelBooking(UserTicket ticket) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x26000000),
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          l10n.cancelBookingConfirmTitle,
          style: const TextStyle(
            fontFamily: AppTextStyles.cairoFontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: AppColors.textMain,
          ),
        ),
        content: Text(
          l10n.cancelBookingConfirmBody,
          style: const TextStyle(
            fontFamily: AppTextStyles.cairoFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 14,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              l10n.cancelBookingNo,
              style: const TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.cancelBookingYes,
              style: const TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _cancelling = true);
    try {
      await (widget.bookingApiService ?? BookingApiService.defaultInstance())
          .cancelBooking(bookingId: ticket.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              l10n.cancelBookingSuccess,
              style: const TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      // Pop back; the calling screen refreshes its ticket list on return.
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _cancelling = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              // Surface the backend reason (visit_already_started,
              // booking_already_used, ...) after the localized message.
              '${l10n.cancelBookingFailed}: $error',
              style: const TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n.ticketDetailsTitle,
          style: const TextStyle(
            fontFamily: AppTextStyles.cairoFontFamily,
            fontWeight: FontWeight.w700,
            color: AppColors.textMain,
          ),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textMain,
        elevation: 0,
        centerTitle: true,
      ),
      body: widget.ticket != null
          ? _buildDetails(context, l10n, widget.ticket!)
          : FutureBuilder<UserTicket?>(
              future: _lookup,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  );
                }
                final ticket = snapshot.data;
                if (ticket == null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.ticketNotFound,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: AppTextStyles.cairoFontFamily,
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }
                return _buildDetails(context, l10n, ticket);
              },
            ),
    );
  }

  Widget _buildDetails(
    BuildContext context,
    AppLocalizations l10n,
    UserTicket ticket,
  ) {
    final statusLabel = _statusLabel(l10n, ticket.status);
    final totalEgp = ticket.totalEgp;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            image: true,
            label: l10n.homeTicketArtworkLabel,
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                kGemTicketArtworkAsset,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF0EBE1)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DetailRow(
                  label: l10n.ticketVisitDate,
                  value: ticket.visitDate == null
                      ? l10n.ticketDateUnavailable
                      : formatVisitDate(context, ticket.visitDate!),
                ),
                if (_ticketType(ticket) != null)
                  _DetailRow(
                    label: l10n.ticketTypeLabel,
                    value: _ticketType(ticket)!,
                  ),
                if (statusLabel != null)
                  _DetailRow(label: l10n.ticketStatus, value: statusLabel),
                if (totalEgp != null)
                  _DetailRow(
                    label: l10n.ticketTotal,
                    value:
                        '${totalEgp.toStringAsFixed(2)} ${ticket.currency ?? 'EGP'}',
                  ),
              ],
            ),
          ),
          // Cancel booking: only offered for confirmed tickets. The
          // booking reference (UUID) stays internal and is never shown.
          if (ticket.status == 'confirmed') ...[
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _cancelling
                    ? null
                    : () => _cancelBooking(ticket),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _cancelling
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        l10n.cancelBooking,
                        style: const TextStyle(
                          fontFamily: AppTextStyles.cairoFontFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String? _ticketType(UserTicket ticket) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return isArabic
        ? (ticket.ticketTypeAr ?? ticket.ticketTypeEn)
        : (ticket.ticketTypeEn ?? ticket.ticketTypeAr);
  }

  static String? _statusLabel(AppLocalizations l10n, String? status) {
    switch (status) {
      case null:
        return null;
      case 'pending':
        return l10n.ticketStatusPending;
      case 'confirmed':
        return l10n.ticketStatusConfirmed;
      case 'cancelled':
        return l10n.ticketStatusCancelled;
      case 'expired':
        return l10n.ticketStatusExpired;
      default:
        return status;
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textMain,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
