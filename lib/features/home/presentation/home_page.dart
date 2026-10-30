import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/gem_content.dart';
import '../data/user_ticket.dart';
import '../data/user_tickets_repository.dart';
import '../../../l10n/app_localizations.dart';
import 'widgets/home_sections.dart';

/// The GEM Home Screen content widget.
///
/// Builds a responsive, scrollable Flutter layout with the GEM black wordmark,
/// recent tickets, book a tour button, gallery, about booking, and articles.
///
/// Navigation callbacks are optional: when a callback is omitted the page
/// routes through the application [GoRouter] (booking checkout, gallery,
/// articles and ticket details). Tests can inject callbacks instead.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.onBookTour,
    this.onGuidedTourTicket,
    this.onAdmissionTicket,
    this.onSeeAllGallery,
    this.onSeeAllArticles,
    this.onOpenGalleryImage,
    this.onOpenArticle,
    this.onOpenTicket,
    this.ticketsLoader,
  });

  final VoidCallback? onBookTour;
  final VoidCallback? onGuidedTourTicket;
  final VoidCallback? onAdmissionTicket;
  final VoidCallback? onSeeAllGallery;
  final VoidCallback? onSeeAllArticles;
  final ValueChanged<int>? onOpenGalleryImage;
  final ValueChanged<GemArticle>? onOpenArticle;
  final ValueChanged<UserTicket>? onOpenTicket;

  /// Override for the signed-in user's tickets (defaults to Firestore).
  final UserTicketsLoader? ticketsLoader;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _ticketsLoading = true;
  List<UserTicket> _tickets = const <UserTicket>[];

  @override
  void initState() {
    super.initState();
    // Fire-and-forget: the first build shows the loading state.
    _loadTickets();
  }

  /// Reloads the tickets from the repository without losing the current
  /// list (the Home screen keeps showing it during a refresh). Cancelled
  /// and expired bookings stay off Home — only active tickets are shown
  /// here; the Tickets tab renders invalid states itself.
  Future<void> _loadTickets() async {
    try {
      final tickets = await (widget.ticketsLoader ?? loadUserTickets)();
      if (!mounted) return;
      setState(() {
        // Only active tickets: confirmed and still QR-eligible — the
        // Worker's `visit_ended` reason (past visit day) hides completed
        // visits even though their status is still 'confirmed', and used
        // (checked-in) tickets are kept off Home too. Used bookings stay
        // listed on the Tickets tab with a disabled View QR button.
        _tickets = tickets
            .where(
              (t) =>
                  (t.status == null || t.status == 'confirmed') &&
                  !(t.used ?? false) &&
                  t.qrReason != 'visit_ended' &&
                  t.qrReason != 'ticket_used',
            )
            .toList();
        _ticketsLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _tickets = const <UserTicket>[];
        _ticketsLoading = false;
      });
    }
  }

  Future<void> _pushFromHome(String route, {Object? extra}) async {
    try {
      await context.push(route, extra: extra);
    } finally {
      // Returning from any pushed page (e.g. the booking checkout with a
      // newly confirmed ticket) refreshes the list without requiring the
      // user to restart the app.
      if (mounted) await _loadTickets();
    }
  }

  void _openBookingFlow() {
    if (widget.onBookTour != null) {
      widget.onBookTour!();
      return;
    }
    _pushFromHome(RoutePaths.bookingCheckout);
  }

  void _openAdmissionTicket() {
    if (widget.onAdmissionTicket != null) {
      widget.onAdmissionTicket!();
      return;
    }
    _pushFromHome(RoutePaths.bookingCheckout);
  }

  void _showComingSoon() {
    if (widget.onGuidedTourTicket != null) {
      widget.onGuidedTourTicket!();
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.homeComingSoon,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _openGallery() {
    if (widget.onSeeAllGallery != null) {
      widget.onSeeAllGallery!();
      return;
    }
    context.push(RoutePaths.gallery);
  }

  void _openGalleryImage(int index) {
    if (widget.onOpenGalleryImage != null) {
      widget.onOpenGalleryImage!(index);
      return;
    }
    context.push('${RoutePaths.galleryViewer}?index=$index');
  }

  void _openArticles() {
    if (widget.onSeeAllArticles != null) {
      widget.onSeeAllArticles!();
      return;
    }
    context.push(RoutePaths.articles);
  }

  void _openArticle(GemArticle article) {
    if (widget.onOpenArticle != null) {
      widget.onOpenArticle!(article);
      return;
    }
    context.push('/articles/${article.id}');
  }

  void _openTicket(UserTicket ticket) {
    if (widget.onOpenTicket != null) {
      widget.onOpenTicket!(ticket);
      return;
    }
    // Returning from the details page (e.g. after cancelling the booking)
    // refreshes the list so the removed ticket disappears.
    _pushFromHome('/tickets/${ticket.id}', extra: ticket);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            // Hieroglyphic background pattern for the top section.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 480,
              child: IgnorePointer(
                child: ShaderMask(
                  shaderCallback: (bounds) {
                    return const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black,
                        Colors.black,
                        Colors.transparent,
                      ],
                      stops: [0.0, 0.75, 1.0],
                    ).createShader(bounds);
                  },
                  blendMode: BlendMode.dstIn,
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
            ),

            // Scrollable home content. The wordmark scrolls away with the
            // page instead of acting as a sticky header.
            SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. GEM Wordmark Header
                    const HomeHeader(),

                    const SizedBox(height: 14),

                    // 2-3. Recent tickets, visit date and Book a tour button
                    _buildTicketsAndBooking(),

                    const SizedBox(height: 24),

                    // 4. Gallery Section
                    GallerySection(
                      onSeeAll: _openGallery,
                      onImageTap: _openGalleryImage,
                    ),

                    const SizedBox(height: 28),

                    // 5. About Booking Section
                    AboutBookingSection(
                      onGuidedTourTicket: _showComingSoon,
                      onAdmissionTicket: _openAdmissionTicket,
                    ),

                    const SizedBox(height: 28),

                    // 6. Articles Section
                    ArticlesSection(
                      onSeeAll: _openArticles,
                      onArticleTap: _openArticle,
                    ),

                    // Padding for bottom navigation spacing
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketsAndBooking() {
    final isLoading = _ticketsLoading;
    final tickets = _tickets;
    final isEmpty = !isLoading && tickets.isEmpty;

    final RecentTicketsStatus status;
    if (isLoading) {
      status = RecentTicketsStatus.loading;
    } else if (tickets.isEmpty) {
      status = RecentTicketsStatus.empty;
    } else {
      status = RecentTicketsStatus.ready;
    }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RecentTicketsSection(
              status: status,
              tickets: tickets,
              onBookTour: _openBookingFlow,
              onTicketTap: _openTicket,
            ),
            // The empty state carries its own "Book a tour" button, so the
            // dedicated section is only rendered once tickets are known to
            // exist (or while loading).
            if (!isEmpty)
              BookATourSection(
                visitDate: isLoading ? null : _nextVisitDate(tickets),
                onBookTour: _openBookingFlow,
              ),
          ],
        );
  }

  /// The earliest upcoming visit date of the user's tickets, if any.
  static DateTime? _nextVisitDate(List<UserTicket> tickets) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime? next;
    for (final ticket in tickets) {
      final date = ticket.visitDate;
      if (date == null) continue;
      if (date.isBefore(today)) continue;
      if (next == null || date.isBefore(next)) next = date;
    }
    return next;
  }
}
