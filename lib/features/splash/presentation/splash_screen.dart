import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Color _backgroundColor = Color(0xFFFFFCF0);

  // Keep 8 seconds temporarily to inspect the background.
  // We will restore the final 2-second duration after verification.
  static const Duration _displayDuration = Duration(seconds: 2);
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _navigationTimer = Timer(_displayDuration, () {
      if (mounted) {
        widget.onFinished();
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: _backgroundColor,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: _backgroundColor,
      ),
      child: Scaffold(
        backgroundColor: _backgroundColor,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final scale = constraints.maxWidth / 375;

            return Stack(
              fit: StackFit.expand,
              children: [
                // Background hieroglyphic pattern.
                Positioned(
                  left: -253 * scale,
                  top: -15 * scale,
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

                // Grand Egyptian Museum logo.
                Center(
                  child: Image.asset(
                    'assets/images/gem_logo.png',
                    width: 250 * scale,
                    height: 243 * scale,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
