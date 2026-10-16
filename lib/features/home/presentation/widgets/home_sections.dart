import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/visit_date_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/gem_content.dart';
import '../../data/user_ticket.dart';

TextStyle _sectionTitleStyle() => const TextStyle(
  fontFamily: AppTextStyles.cairoFontFamily,
  fontSize: 20,
  fontWeight: FontWeight.w700,
  color: AppColors.textMain,
  height: 1.3,
);

/// Top header section displaying the GEM black wordmark with Eye of Horus
/// overlaid on the hieroglyphic pattern background.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Image.asset(
          'assets/images/home/gem_wordmark.png',
          height: 28,
          fit: BoxFit.contain,
          semanticLabel: l10n.homeWordmarkLabel,
        ),
      ),
    );
  }
}

/// Primary orange "Book a tour" call-to-action button.
class BookTourButton extends StatelessWidget {
  const BookTourButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x38EE7103),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: SizedBox(
        width: 184,
        height: 46,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20),
          ),
          child: Text(
            l10n.homeBookTour,
            style: const TextStyle(
              fontFamily: AppTextStyles.cairoFontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// Loading, empty and ready states of the "Recent tickets" section.
enum RecentTicketsStatus { loading, empty, ready }

/// "Recent tickets" section backed by the signed-in user's real tickets.
///
/// When the user has no tickets the cards are replaced by a localized empty
/// state with a "Book a tour" button. When tickets exist they are shown in a
/// horizontal carousel using the supplied admission ticket artwork, with the
/// actual visit date displayed underneath each ticket.
class RecentTicketsSection extends StatelessWidget {
  const RecentTicketsSection({
    super.key,
    this.status = RecentTicketsStatus.empty,
    this.tickets = const <UserTicket>[],
    this.onBookTour,
    this.onTicketTap,
  });

  final RecentTicketsStatus status;
  final List<UserTicket> tickets;
  final VoidCallback? onBookTour;
  final ValueChanged<UserTicket>? onTicketTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.homeRecentTickets, style: _sectionTitleStyle()),
          const SizedBox(height: 14),
          switch (status) {
            RecentTicketsStatus.loading => const SizedBox(
              height: 120,
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2.5,
                ),
              ),
            ),
            RecentTicketsStatus.empty => Column(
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
                BookTourButton(onPressed: onBookTour),
              ],
            ),
            RecentTicketsStatus.ready => SizedBox(
              height: 170,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: tickets.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final ticket = tickets[index];
                  return _TicketCard(
                    ticket: ticket,
                    onTap: onTicketTap == null
                        ? null
                        : () => onTicketTap!(ticket),
                  );
                },
              ),
            ),
          },
        ],
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket, this.onTap});

  final UserTicket ticket;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visitDate = ticket.visitDate;

    return Semantics(
      button: true,
      label: visitDate == null
          ? l10n.homeTicketArtworkLabel
          : '${l10n.homeTicketArtworkLabel}, '
                '${formatVisitDate(context, visitDate)}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 260,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  kGemTicketArtworkAsset,
                  height: 122,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                visitDate == null
                    ? l10n.ticketDateUnavailable
                    : formatVisitDate(context, visitDate),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMain,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Visit date display and "Book a tour" call-to-action button.
class BookATourSection extends StatelessWidget {
  const BookATourSection({super.key, this.visitDate, this.onBookTour});

  /// The user's next upcoming visit date, when known.
  final DateTime? visitDate;
  final VoidCallback? onBookTour;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (visitDate != null) ...[
          const SizedBox(height: 16),
          Text(
            formatVisitDate(context, visitDate!),
            style: const TextStyle(
              fontFamily: AppTextStyles.cairoFontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textMain,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
        ] else
          const SizedBox(height: 8),
        BookTourButton(onPressed: onBookTour),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Horizontal gallery section displaying museum images.
class GallerySection extends StatelessWidget {
  const GallerySection({
    super.key,
    this.images = GemGallery.images,
    this.onSeeAll,
    this.onImageTap,
  });

  final List<String> images;
  final VoidCallback? onSeeAll;
  final ValueChanged<int>? onImageTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(l10n.homeGallery, style: _sectionTitleStyle()),
              GestureDetector(
                onTap: onSeeAll,
                child: Text(
                  l10n.homeSeeAll,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.cairoFontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 148,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onImageTap == null ? null : () => onImageTap!(index),
                child: Semantics(
                  image: true,
                  label: l10n.homeGalleryImageLabel(index + 1),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      images[index],
                      width: 154,
                      height: 148,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// "About Booking" section with informational copy and ticket action buttons.
class AboutBookingSection extends StatelessWidget {
  const AboutBookingSection({
    super.key,
    this.onGuidedTourTicket,
    this.onAdmissionTicket,
  });

  final VoidCallback? onGuidedTourTicket;
  final VoidCallback? onAdmissionTicket;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.homeAboutBooking, style: _sectionTitleStyle()),
          const SizedBox(height: 12),
          Text(
            l10n.homeAboutBookingBody,
            style: const TextStyle(
              fontFamily: AppTextStyles.cairoFontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onGuidedTourTicket,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: Text(
                      l10n.homeGuidedTourTicket,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: AppTextStyles.cairoFontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onAdmissionTicket,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: Text(
                      l10n.homeAdmissionTicket,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: AppTextStyles.cairoFontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Articles" section displaying the supplied article cards.
class ArticlesSection extends StatelessWidget {
  const ArticlesSection({super.key, this.onSeeAll, this.onArticleTap});

  final VoidCallback? onSeeAll;
  final ValueChanged<GemArticle>? onArticleTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(l10n.homeArticles, style: _sectionTitleStyle()),
              GestureDetector(
                onTap: onSeeAll,
                child: Text(
                  l10n.homeSeeAll,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.cairoFontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final article in GemArticle.all) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ArticleCard(
              article: article,
              onTap: onArticleTap == null
                  ? null
                  : () => onArticleTap!(article),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

/// Reusable article card used by the Home section and the Articles page.
class ArticleCard extends StatelessWidget {
  const ArticleCard({super.key, required this.article, this.onTap});

  final GemArticle article;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isMask = article.cardStyle == GemArticleCardStyle.mask;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF0EBE1), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: isMask ? _buildMaskLayout(l10n) : _buildPhotoLayout(l10n),
        ),
      ),
    );
  }

  Widget _buildMaskLayout(AppLocalizations l10n) {
    return Stack(
      children: [
        PositionedDirectional(
          end: 0,
          bottom: 0,
          top: 10,
          width: 140,
          child: Semantics(
            image: true,
            label: article.imageLabel(l10n),
            excludeSemantics: true,
            child: Image.asset(
              article.assetPath,
              fit: BoxFit.contain,
              alignment: AlignmentDirectional.bottomEnd,
              excludeFromSemantics: true,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 14,
            top: 14,
            bottom: 14,
            end: 120,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                article.preview(l10n),
                style: const TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textMain,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.homeSeeMore,
                style: const TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMain,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoLayout(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.preview(l10n),
                  style: const TextStyle(
                    fontFamily: AppTextStyles.cairoFontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textMain,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.homeSeeMore,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.cairoFontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMain,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Semantics(
            image: true,
            label: article.imageLabel(l10n),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                article.assetPath,
                width: 105,
                height: 105,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
