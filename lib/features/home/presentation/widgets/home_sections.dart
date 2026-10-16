import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Top header section displaying the GEM black wordmark with Eye of Horus
/// overlaid on the hieroglyphic pattern background.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Image.asset(
          'assets/images/home/gem_wordmark.png',
          height: 28,
          fit: BoxFit.contain,
          semanticLabel: 'GEM logo',
        ),
      ),
    );
  }
}

/// "Recent tickets" section displaying the static admission ticket image.
class RecentTicketsSection extends StatelessWidget {
  const RecentTicketsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent tickets',
            style: TextStyle(
              fontFamily: AppTextStyles.cairoFontFamily,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textMain,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/home/tickets/admission_ticket.png',
              width: double.infinity,
              fit: BoxFit.contain,
              semanticLabel: 'Admission ticket - GEM Discovery Challenge',
            ),
          ),
        ],
      ),
    );
  }
}

/// Visit date display and "Book a tour" call-to-action button.
class BookATourSection extends StatelessWidget {
  const BookATourSection({super.key, this.onBookTour});

  final VoidCallback? onBookTour;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 16),
        const Text(
          'Tue, 30 Dec 2025',
          style: TextStyle(
            fontFamily: AppTextStyles.cairoFontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textMain,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Container(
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
              onPressed: onBookTour,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: const Text(
                'Book a tour',
                style: TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Horizontal gallery section displaying museum images.
class GallerySection extends StatelessWidget {
  const GallerySection({super.key, this.onSeeAll});

  final VoidCallback? onSeeAll;

  static const List<String> _galleryImages = [
    'assets/images/home/gallery/gem_exterior_night.jpg',
    'assets/images/home/gallery/gem_pyramid_interior.jpg',
    'assets/images/home/gallery/grand_staircase.jpg',
    'assets/images/home/gallery/seated_statues.jpg',
  ];

  @override
  Widget build(BuildContext context) {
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
              const Text(
                'Gallery',
                style: TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMain,
                  height: 1.3,
                ),
              ),
              GestureDetector(
                onTap: onSeeAll,
                child: const Text(
                  'see all',
                  style: TextStyle(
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
            itemCount: _galleryImages.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  _galleryImages[index],
                  width: 154,
                  height: 148,
                  fit: BoxFit.cover,
                  semanticLabel: 'Gallery image ${index + 1}',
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About Booking',
            style: TextStyle(
              fontFamily: AppTextStyles.cairoFontFamily,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textMain,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Our integrated booking service is your direct gateway to an '
            'unforgettable historical journey, enjoy a seamless and secure '
            'experience, allowing you to easily browse select from a range '
            'of tour options, and complete your booking all in one place. '
            'We offer instant confirmation and digital tickets for your '
            'convenience, ensuring your visit to the Grand Egyptian '
            'Museum begins with ease and excitement.',
            style: TextStyle(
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
                    child: const Text(
                      'Guided tour ticket',
                      textAlign: TextAlign.center,
                      style: TextStyle(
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
                    child: const Text(
                      'Admission ticket',
                      textAlign: TextAlign.center,
                      style: TextStyle(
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

/// "Articles" section displaying cards for Tutankhamun and Ramses II.
class ArticlesSection extends StatelessWidget {
  const ArticlesSection({super.key, this.onSeeAll});

  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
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
              const Text(
                'Articles',
                style: TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMain,
                  height: 1.3,
                ),
              ),
              GestureDetector(
                onTap: onSeeAll,
                child: const Text(
                  'see all',
                  style: TextStyle(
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
        // Tutankhamun Card.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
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
              child: Stack(
                children: [
                  // Mask positioned on the right edge.
                  Positioned(
                    right: 0,
                    bottom: 0,
                    top: 10,
                    width: 140,
                    child: Image.asset(
                      'assets/images/home/articles/tutankhamun_mask.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomRight,
                      semanticLabel: 'Tutankhamun golden mask',
                    ),
                  ),
                  // Article text column with right padding to clear the mask.
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 14,
                      top: 14,
                      bottom: 14,
                      right: 120,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Tutankhamun, often called the "Boy King," '
                          'ascended to the throne of Egypt around the age of '
                          'nine and ruled. His reign was relatively minor '
                          'politically, focused on restoring the traditional '
                          'polytheistic religion and the power of the old gods '
                          'after the radical monotheistic revolution of his '
                          'predecessor, Akhenaten. Despite his short and '
                          'unremarkable rule, his name became a global '
                          'phenomenon centuries after his death.',
                          style: TextStyle(
                            fontFamily: AppTextStyles.cairoFontFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textMain,
                            height: 1.55,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'see more..',
                          style: TextStyle(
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
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Ramses II Card.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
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
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Ramses II, known as Ramses the Great, was the third '
                            'pharaoh of the Nineteenth Dynasty and is often '
                            'regarded as the most powerful and celebrated pharaoh '
                            'of the Egyptian Empire.',
                            style: TextStyle(
                              fontFamily: AppTextStyles.cairoFontFamily,
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textMain,
                              height: 1.55,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'see more..',
                            style: TextStyle(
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
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/home/articles/ramses_ii_gem.jpg',
                        width: 105,
                        height: 105,
                        fit: BoxFit.cover,
                        semanticLabel: 'Ramses II statue at GEM',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
