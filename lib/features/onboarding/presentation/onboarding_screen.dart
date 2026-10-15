import 'package:flutter/material.dart';

import 'widgets/onboarding_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  /// Called when the user skips onboarding or finishes the last page.
  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;

  static const Duration _transitionDuration = Duration(milliseconds: 300);

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    if (!_pageController.hasClients) return;

    _pageController.animateToPage(
      page,
      duration: _transitionDuration,
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: _pageController,
      children: [
        // Page 1: Discover the Grand Egyptian Museum.
        OnboardingPage(
          imageAsset: 'assets/images/onboarding_1.png',
          title: 'GRAND —\nEGYPTIAN\nMUSEUM',
          description:
              'Discover history like never before.\n'
              'Book your visit in minutes.',
          activeStarIndex: 0,
          showBackButton: false,
          showSkipButton: true,
          showTopLogo: false,
          showNextArrow: true,
          onNext: () => _goToPage(1),
          onSkip: widget.onFinished,
        ),

        // Page 2: Flexible visit options.
        OnboardingPage(
          imageAsset: 'assets/images/onboarding_2.png',
          title: 'GRAND —\nEGYPTIAN\nMUSEUM',
          description:
              'Flexible options that suit your day.\n'
              'Skip the queues and plan ahead.',
          activeStarIndex: 1,
          showBackButton: true,
          showSkipButton: true,
          showTopLogo: false,
          showNextArrow: true,
          onBack: () => _goToPage(0),
          onNext: () => _goToPage(2),
          onSkip: widget.onFinished,
        ),

        // Page 3: Explore iconic artifacts and tours.
        OnboardingPage(
          imageAsset: 'assets/images/onboarding_3.png',
          title: 'GRAND —\nEGYPTIAN\nMUSEUM',
          description:
              'Access iconic artifacts & curated tours.\n'
              'Your adventure starts here.',
          activeStarIndex: 2,
          showBackButton: true,
          showSkipButton: false,
          showTopLogo: true,
          showNextArrow: false,
          nextButtonLabel: 'Get Started',
          onBack: () => _goToPage(1),
          onNext: widget.onFinished,
          onSkip: widget.onFinished,
        ),
      ],
    );
  }
}
