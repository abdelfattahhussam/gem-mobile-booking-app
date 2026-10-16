import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';

/// Shared scaffold for authentication screens: background color, hieroglyph
/// pattern, SafeArea, keyboard dismissal, and title/body/footer slots.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.body,
    required this.footer,
    this.footerGap = AppDimens.footerMinGap,
  });

  final Widget title;
  final Widget body;
  final Widget footer;
  final double footerGap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / AppDimens.designWidth;

          return Stack(
            fit: StackFit.expand,
            children: [
              // Background hieroglyphic pattern.
              Positioned(
                left: -279 * scale,
                top: -11 * scale,
                width: 844 * scale,
                height: 844 * scale,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.05,
                    child: Image.asset(
                      'assets/images/gem_background_pattern.png',
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.high,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                  child: Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, viewportConstraints) {
                            return SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                horizontal:
                                    AppDimens.screenHorizontalPadding,
                              ),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: viewportConstraints.maxHeight,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(
                                      height: AppDimens.titleTopSpacing,
                                    ),
                                    title,
                                    body,
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: footerGap),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.screenHorizontalPadding,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: footer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
