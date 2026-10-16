import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Formats a visit date with the currently selected locale.
///
/// Falls back to English formatting when the locale data is unavailable
/// (for example in isolated widget tests without localization delegates).
String formatVisitDate(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).toString();
  return formatVisitDateForLocale(locale, date);
}

/// Formats a visit date for an explicit BCP-47 style locale tag.
String formatVisitDateForLocale(String locale, DateTime date) {
  try {
    return DateFormat('EEE, d MMM yyyy', locale).format(date);
  } catch (_) {
    return DateFormat('EEE, d MMM yyyy', 'en').format(date);
  }
}
