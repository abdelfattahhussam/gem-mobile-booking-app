/// Shared GEM authentication spacing, sizes and shapes.
///
/// Measurements refer to the Figma 375 x 812 logical-pixel design frame.
abstract final class AppDimens {
  /// Design reference width used to scale pattern offsets.
  static const double designWidth = 375;

  /// Horizontal screen padding.
  static const double screenHorizontalPadding = 16;

  /// Full content width (375 - 2 * 16).
  static const double contentWidth = 343;

  /// Distance from the safe-area top to the auth title.
  static const double titleTopSpacing = 24;

  /// Standard input field height.
  static const double inputHeight = 44;

  /// Input border radius.
  static const double inputRadius = 16;

  /// Input inner padding (`10px 14px`).
  static const double inputPaddingVertical = 10;
  static const double inputPaddingHorizontal = 14;

  /// Label-to-input gap.
  static const double labelGap = 6;

  /// Gap between helper/error row and field.
  static const double helperGap = 6;

  /// Helper / error row height.
  static const double helperRowHeight = 20;

  /// Gap between fields.
  static const double fieldGap = 16;

  /// Primary and Google button size.
  static const double buttonWidth = 343;
  static const double buttonHeight = 48;
  static const double buttonRadius = 16;

  /// Sign Up: title-to-form gap.
  static const double signUpTitleToFormGap = 24;

  /// Sign Up: form-to-button gap.
  static const double signUpFormToButtonGap = 19;

  /// Sign Up: button-to-footer gap.
  static const double signUpButtonToFooterGap = 19;

  /// Sign Up: footer-to-guest gap.
  static const double signUpFooterToGuestGap = 24;

  /// Sign In: title-to-form gap.
  static const double signInTitleToFormGap = 56;

  /// Sign In: gap above the links row.
  static const double signInLinksTopGap = 8;

  /// Sign In: gap below the links row.
  static const double signInLinksBottomGap = 22;

  /// Gap around the Or divider.
  static const double orDividerGap = 16;

  /// Minimum gap above the bottom-anchored footer.
  static const double footerMinGap = 24;

  /// Forgot password: gap between title and subtitle.
  static const double forgotTitleToSubtitleGap = 12;

  /// Forgot password: gap between subtitle and email field.
  static const double forgotSubtitleToFieldGap = 24;

  /// Forgot password: gap between field and button.
  static const double forgotFieldToButtonGap = 24;

  /// Country selector width inside PhoneField.
  static const double countryCodeWidth = 59;

  /// Country selector padding (`10px 12px 10px 14px`).
  static const double countryPaddingTop = 10;
  static const double countryPaddingEnd = 12;
  static const double countryPaddingBottom = 10;
  static const double countryPaddingStart = 14;

  /// Gap between ISO code and chevron.
  static const double countryInnerGap = 4;

  /// Maximum title width so titles wrap onto two lines.
  static const double authTitleMaxWidth = 195;

  /// Resend cooldown after a password-reset email (seconds).
  static const int resendCooldownSeconds = 60;
}
