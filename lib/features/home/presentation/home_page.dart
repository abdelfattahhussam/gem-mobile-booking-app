import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import 'widgets/home_sections.dart';

/// The GEM Home Screen content widget.
///
/// Builds a responsive, scrollable Flutter layout with the GEM black wordmark,
/// recent tickets, visit date, book a tour button, gallery, about booking, and articles.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    this.onBookTour,
    this.onGuidedTourTicket,
    this.onAdmissionTicket,
    this.onSeeAllGallery,
    this.onSeeAllArticles,
  });

  final VoidCallback? onBookTour;
  final VoidCallback? onGuidedTourTicket;
  final VoidCallback? onAdmissionTicket;
  final VoidCallback? onSeeAllGallery;
  final VoidCallback? onSeeAllArticles;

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

            // Scrollable home content.
            SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. GEM Wordmark Header
                    const HomeHeader(),

                    const SizedBox(height: 14),

                    // 2. Recent Tickets Section
                    const RecentTicketsSection(),

                    // 3. Visit Date & Book a tour button
                    BookATourSection(onBookTour: onBookTour),

                    const SizedBox(height: 24),

                    // 4. Gallery Section
                    GallerySection(onSeeAll: onSeeAllGallery),

                    const SizedBox(height: 28),

                    // 5. About Booking Section
                    AboutBookingSection(
                      onGuidedTourTicket: onGuidedTourTicket,
                      onAdmissionTicket: onAdmissionTicket,
                    ),

                    const SizedBox(height: 28),

                    // 6. Articles Section
                    ArticlesSection(onSeeAll: onSeeAllArticles),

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
}
