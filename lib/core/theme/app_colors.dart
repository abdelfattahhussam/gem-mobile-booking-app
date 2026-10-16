import 'package:flutter/material.dart';

/// Shared GEM authentication and application colors.
abstract final class AppColors {
  /// Auth screen background.
  static const Color background = Color(0xFFFFFDF9);

  /// Primary buttons, links, helper text.
  static const Color primary = Color(0xFFEE7103);

  /// Headings and footer text.
  static const Color titleBrown = Color(0xFF7B6955);

  /// Field labels and entered text.
  static const Color textMain = Color(0xFF131313);

  /// Placeholders and chevrons.
  static const Color textSecondary = Color(0xFF686868);

  /// Input field fill (white at 50% opacity).
  static const Color inputFill = Color(0x80FFFFFF);

  /// Standard input border.
  static const Color inputBorder = Color(0xFFDCD5C8);

  /// Password visibility icons.
  static const Color iconMuted = Color(0xFFDCDCDC);

  /// Text on primary buttons.
  static const Color onPrimary = Color(0xFFF3F3F3);

  /// Guest action text.
  static const Color guestText = Color(0xFF444444);

  /// Validation and form errors.
  static const Color error = Color(0xFFD92D20);
}
