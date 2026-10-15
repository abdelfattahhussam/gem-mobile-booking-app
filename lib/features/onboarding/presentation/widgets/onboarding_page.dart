import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.imageAsset,
    required this.title,
    required this.description,
    required this.onNext,
    required this.onSkip,
    this.onBack,
    this.nextButtonLabel = 'Next',
    this.skipButtonLabel = 'Skip',
    this.showBackButton = false,
    this.showSkipButton = true,
    this.showTopLogo = false,
    this.showStars = true,
    this.showAnkh = true,
    this.showNextArrow = true,
    this.activeStarIndex = 0,
    this.textDirection = TextDirection.ltr,
  }) : assert(activeStarIndex >= 0 && activeStarIndex <= 2);

  final String imageAsset;
  final String title;
  final String description;

  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback? onBack;

  final String nextButtonLabel;
  final String skipButtonLabel;

  final bool showBackButton;
  final bool showSkipButton;
  final bool showTopLogo;
  final bool showStars;
  final bool showAnkh;
  final bool showNextArrow;

  final int activeStarIndex;
  final TextDirection textDirection;

  static const double _designWidth = 375;
  static const double _designHeight = 812;

  static const Color _accentColor = Color(0xFFEE7103);
  static const Color _darkColor = Color(0xFF1D1D1D);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: _darkColor,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: _darkColor,
      ),
      child: Material(
        color: _darkColor,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            // Full-screen background.
            Positioned.fill(
              child: Image.asset(
                'assets/images/onboarding_background.png',
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
            ),

            // Fill the screen width without shrinking the design
            // to fit a shorter area and vertically centering it.
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.fitWidth,
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: _designWidth,
                  height: _designHeight,
                  child: Directionality(
                    textDirection: textDirection,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Main museum image.
                        Positioned(
                          left: 24,
                          top: 58,
                          width: 327,
                          height: 552,
                          child: Image.asset(
                            imageAsset,
                            fit: BoxFit.fill,
                            filterQuality: FilterQuality.high,
                            excludeFromSemantics: true,
                          ),
                        ),

                        // Back button.
                        if (showBackButton && onBack != null)
                          Positioned(
                            left: 32,
                            top: 66,
                            width: 24,
                            height: 24,
                            child: Material(
                              color: _accentColor,
                              shape: const CircleBorder(),
                              child: InkWell(
                                onTap: onBack,
                                customBorder: const CircleBorder(),
                                child: Icon(
                                  textDirection == TextDirection.rtl
                                      ? Icons.arrow_forward_rounded
                                      : Icons.arrow_back_rounded,
                                  color: Colors.white,
                                  size: 17,
                                ),
                              ),
                            ),
                          ),

                        // Skip button.
                        if (showSkipButton)
                          Positioned(
                            left: 257,
                            top: 58,
                            width: 94,
                            height: 30,
                            child: Material(
                              color: _accentColor,
                              borderRadius: BorderRadius.circular(8),
                              child: InkWell(
                                onTap: onSkip,
                                borderRadius: BorderRadius.circular(8),
                                child: Center(
                                  child: Text(
                                    skipButtonLabel,
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      decoration: TextDecoration.underline,
                                      decorationColor: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // GEM logo on the final page.
                        if (showTopLogo)
                          Positioned(
                            left: 258,
                            top: 62,
                            width: 93,
                            height: 26,
                            child: Image.asset(
                              'assets/images/onboarding_gem_logo.png',
                              fit: BoxFit.contain,
                              excludeFromSemantics: true,
                            ),
                          ),

                        // Three stars; only the active one is orange.
                        if (showStars)
                          Positioned(
                            left: 31,
                            top: 544,
                            width: 56,
                            height: 16,
                            child: Row(
                              textDirection: TextDirection.ltr,
                              children: List.generate(3, (index) {
                                return Padding(
                                  padding: EdgeInsets.only(
                                    right: index == 2 ? 0 : 4,
                                  ),
                                  child: Image.asset(
                                    index == activeStarIndex
                                        ? 'assets/images/onboarding_star.png'
                                        : 'assets/images/onboarding_star_white.png',
                                    width: 16,
                                    height: 16,
                                    fit: BoxFit.contain,
                                    excludeFromSemantics: true,
                                  ),
                                );
                              }),
                            ),
                          ),

                        // Title and Ankh icon.
                        // Give the title the full 168 px area so
                        // "GRAND —" stays on one line.
                        Positioned(
                          left: 24,
                          top: 576,
                          width: 168,
                          height: 90,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: Text(
                                  title,
                                  maxLines: 3,
                                  textAlign: TextAlign.start,
                                  overflow: TextOverflow.clip,
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 32,
                                    height: 0.94,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),

                              if (showAnkh)
                                Positioned(
                                  left: 144,
                                  bottom: 0,
                                  width: 24,
                                  height: 24,
                                  child: Image.asset(
                                    'assets/images/ankh_icon.png',
                                    fit: BoxFit.contain,
                                    excludeFromSemantics: true,
                                  ),
                                ),
                            ],
                          ),
                        ),

                        // Two-line description.
                        Positioned(
                          left: 24,
                          top: 674,
                          width: 299,
                          height: 44,
                          child: Text(
                            description,
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              height: 1.4,
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        // Next / Get Started button.
                        Positioned(
                          left: 24,
                          top: 734,
                          width: 327,
                          height: 48,
                          child: Material(
                            color: _accentColor,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              onTap: onNext,
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: showNextArrow
                                    ? Row(
                                        textDirection: TextDirection.ltr,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            nextButtonLabel,
                                            style: const TextStyle(
                                              fontFamily: 'Cairo',
                                              fontSize: 20,
                                              height: 1.1,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                          Container(
                                            width: 24,
                                            height: 24,
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                            alignment: Alignment.center,
                                            child: const Icon(
                                              Icons.arrow_forward,
                                              size: 17,
                                              color: _accentColor,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Center(
                                        child: Text(
                                          nextButtonLabel,
                                          style: const TextStyle(
                                            fontFamily: 'Cairo',
                                            fontSize: 20,
                                            height: 1.1,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
