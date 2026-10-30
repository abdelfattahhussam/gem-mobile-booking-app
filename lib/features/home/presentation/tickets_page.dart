import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../data/user_ticket.dart';
import '../data/user_tickets_repository.dart';

/// The "Tickets" screen shown by the Bookings bottom-navigation tab.
///
/// Matches the Figma Tickets design: circular back button, centered title,
/// hieroglyphic background pattern, and one block per confirmed booking of
/// the signed-in user (ticket card, visit date, time slot, view location
/// and a View QR button backed by the server-issued `ticketToken`).
///
/// Data comes from the Worker/D1 repository (`GET /api/bookings/my`).
/// Cancelled bookings (which the Worker keeps returning for record
/// purposes) are never listed here, and no invalid entry QR can be
/// rendered: the View QR button and dialog are driven by the
/// Worker-computed `qrEligible` (Cairo time).
class TicketsPage extends StatefulWidget {
  const TicketsPage({super.key, this.ticketsLoader});

  /// Override for the signed-in user's tickets (defaults to the Worker).
  final UserTicketsLoader? ticketsLoader;

  @override
  State<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends State<TicketsPage> {
  bool _loading = true;
  List<UserTicket> _tickets = const <UserTicket>[];

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    try {
      final tickets = await (widget.ticketsLoader ?? loadUserTickets)();
      if (!mounted) return;
      setState(() {
        // Cancelled bookings exist in D1 but are never listed as tickets;
        // ended-visit ones stay listed with a disabled View QR button.
        _tickets = tickets.where((t) => t.status != 'cancelled').toList();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _tickets = const <UserTicket>[];
        _loading = false;
      });
    }
  }

  Future<void> _pushFromTickets(String route) async {
    try {
      await context.push(route);
    } finally {
      // Returning from the booking flow refreshes the list so a newly
      // confirmed ticket appears without restarting the app.
      if (mounted) await _loadTickets();
    }
  }

  void _goBackToHome() {
    if (GoRouter.of(context).canPop()) {
      GoRouter.of(context).pop();
      return;
    }
    context.go(RoutePaths.home);
  }

  void _showTicketQr(UserTicket ticket) {
    final l10n = AppLocalizations.of(context)!;
    // Defence in depth: eligibility comes from the Worker (Cairo time);
    // never render an entry QR for a cancelled / used / ended slot.
    if (!ticket.hasEntryQr) return;

    showDialog<void>(
      context: context,
      barrierColor: const Color(0x26000000),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: QrImageView(
                    // The exact server-issued token of THIS booking. The
                    // key carries it so tests can assert the right token
                    // is encoded per booking.
                    key: ValueKey<String>(
                      'ticket-qr:${ticket.id}:${ticket.ticketToken}',
                    ),
                    data: ticket.ticketToken ?? '',
                    version: QrVersions.auto,
                    size: 200,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${l10n.ticketReference}: ${ticket.id}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.fieldLabel.copyWith(
                    color: AppColors.primary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      MaterialLocalizations.of(dialogContext)
                          .closeButtonTooltip,
                      style: const TextStyle(
                        fontFamily: AppTextStyles.cairoFontFamily,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openLocation() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=Grand+Egyptian+Museum',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // No maps app / browser available; ignore the tap.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Hieroglyphic background pattern (PNG asset, like Home).
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.06,
                child: Image.asset(
                  'assets/images/gem_background_pattern.png',
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(l10n),
                if (_loading)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 2.5,
                      ),
                    ),
                  )
                else if (_tickets.isEmpty)
                  Expanded(child: _buildEmptyState(l10n))
                else
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      itemCount: _tickets.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 24),
                      itemBuilder: (context, index) =>
                          _TicketBlock(
                        ticket: _tickets[index],
                        onViewQr: () => _showTicketQr(_tickets[index]),
                        onOpenLocation: _openLocation,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: SizedBox(
        height: 45,
        child: Stack(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _CircularIconButton(
                icon: Icons.arrow_back,
                onPressed: _goBackToHome,
              ),
            ),
            Center(
              child: Text(
                l10n.ticketsTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontWeight: FontWeight.w500,
                  fontSize: 24,
                  height: 45 / 24,
                  letterSpacing: -0.019 * 24,
                  color: AppColors.textMain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.homeEmptyTickets,
            style: const TextStyle(
              fontFamily: AppTextStyles.cairoFontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => _pushFromTickets(RoutePaths.bookingCheckout),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                l10n.homeBookTour,
                style: const TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircularIconButton extends StatelessWidget {
  const _CircularIconButton({required this.icon, this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: Material(
        color: AppColors.primary,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
      ),
    );
  }
}

class _TicketBlock extends StatelessWidget {
  const _TicketBlock({
    required this.ticket,
    this.onViewQr,
    this.onOpenLocation,
  });

  final UserTicket ticket;
  final VoidCallback? onViewQr;
  final VoidCallback? onOpenLocation;

  String? _ticketName(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return isArabic
        ? (ticket.ticketTypeAr ?? ticket.ticketTypeEn)
        : (ticket.ticketTypeEn ?? ticket.ticketTypeAr);
  }

  String _formatDate(AppLocalizations l10n) {
    // Prefer the raw Worker/D1 date (`yyyy-MM-dd`, as in the design).
    final raw = ticket.visitDateRaw;
    if (raw != null && raw.isNotEmpty) return raw;
    final date = ticket.visitDate;
    if (date == null) return l10n.ticketDateUnavailable;
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _formatTime(AppLocalizations l10n) {
    final time = ticket.startTime;
    if (time == null || time.isEmpty) return l10n.ticketDateUnavailable;
    return time;
  }

  String _formatPrice(UserTicket ticket) {
    final total = ticket.totalPiasters;
    final currency = ticket.currency ?? 'EGP';
    if (total == null) return currency;
    final egp = total / 100.0;
    final formatted = egp == egp.roundToDouble()
        ? egp.toStringAsFixed(0)
        : egp.toStringAsFixed(2);
    return '$formatted$currency';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = _ticketName(context);
    final disabledNote = _qrDisabledNoteLabel(l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Ticket card (Frame 19).
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFF1F1F1)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/home/tickets/admission_ticket.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name ?? l10n.ticketDateUnavailable,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppTextStyles.cairoFontFamily,
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                        height: 30 / 16,
                        color: AppColors.textMain,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          l10n.ticketQuantityLabel,
                          style: const TextStyle(
                            fontFamily: AppTextStyles.cairoFontFamily,
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                            height: 26 / 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${ticket.quantity ?? 1}',
                          style: const TextStyle(
                            fontFamily: AppTextStyles.cairoFontFamily,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            height: 26 / 14,
                            color: AppColors.primary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          l10n.ticketPriceLabel,
                          style: const TextStyle(
                            fontFamily: AppTextStyles.cairoFontFamily,
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                            height: 26 / 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            _formatPrice(ticket),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTextStyles.cairoFontFamily,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              height: 26 / 14,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Visit date, time slot and view location rows (Frame 752).
        _InfoRow(label: l10n.ticketDateLabel, value: _formatDate(l10n)),
        _InfoRow(label: l10n.ticketTimeSlotLabel, value: _formatTime(l10n)),
        Row(
          children: [
            Text(
              l10n.ticketViewLocation,
              style: const TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontWeight: FontWeight.w400,
                fontSize: 16,
                height: 30 / 16,
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: 40,
              height: 40,
              child: Material(
                color: AppColors.primary,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onOpenLocation,
                  customBorder: const CircleBorder(),
                  child: const Icon(
                    Icons.location_on_outlined,
                    size: 24,
                    color: Color(0xFFE3E3E3),
                  ),
                ),
              ),
            ),
          ],
        ),
        // Entry QR: always offered, but only tappable for tickets the
        // Worker still marks as eligible (Cairo time). Disabled tickets
        // show their state instead.
        if (onViewQr != null) ...[
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: ticket.hasEntryQr ? onViewQr : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                disabledBackgroundColor: const Color(0x29EE7103),
                disabledForegroundColor:
                    AppColors.textSecondary.withValues(alpha: 0.8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                l10n.ticketViewQr,
                style: const TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          // Localized reason for the disabled button, if any.
          if (disabledNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              disabledNote,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontWeight: FontWeight.w400,
                fontSize: 14,
                height: 26 / 14,
                color: AppColors.error,
              ),
            ),
          ],
        ],
      ],
    );
  }

  String _qrDisabledNoteLabel(AppLocalizations l10n) {
    switch (ticket.qrReason) {
      case 'ticket_used':
        return l10n.ticketStatusUsed;
      case 'booking_cancelled':
        return l10n.ticketStatusCancelled;
      case 'visit_ended':
        return l10n.ticketVisitEnded;
    }
    // No explicit reason: derive from the booking status.
    switch (ticket.status) {
      case 'cancelled':
        return l10n.ticketStatusCancelled;
      case 'used':
        return l10n.ticketStatusUsed;
      case 'expired':
        return l10n.ticketStatusExpired;
      default:
        return '';
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontWeight: FontWeight.w400,
                fontSize: 16,
                height: 30 / 16,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontFamily: AppTextStyles.cairoFontFamily,
              fontWeight: FontWeight.w600,
              fontSize: 16,
              height: 30 / 16,
              color: AppColors.textMain,
            ),
          ),
        ],
      ),
    );
  }
}
