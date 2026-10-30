import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the app language (Arabic/English) switchable and persistent.
///
/// The stored preference survives app restarts; the default stays Arabic
/// as before this feature existed.
class LocaleService {
  LocaleService._();
  static final LocaleService instance = LocaleService._();

  static const String _readKey = 'preferred_language';
  static const String defaultLanguageCode = 'ar';

  final ValueNotifier<Locale> notifier = ValueNotifier<Locale>(
    const Locale(defaultLanguageCode),
  );

  Locale get locale => notifier.value;
  String get languageCode => notifier.value.languageCode;

  /// Forwarded listeners so widgets can observe the language without
  /// reaching into [notifier].
  void addListener(VoidCallback listener) => notifier.addListener(listener);

  void removeListener(VoidCallback listener) =>
      notifier.removeListener(listener);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_readKey);
      final resolved = (stored == 'en' || stored == 'ar')
          ? stored!
          : defaultLanguageCode;
      notifier.value = Locale(resolved);
    } catch (_) {
      notifier.value = const Locale(defaultLanguageCode);
    }
  }

  Future<void> setLanguage(String languageCode) async {
    notifier.value = Locale(languageCode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_readKey, languageCode);
    } catch (_) {
      // Persistence failure keeps the in-memory choice for this session.
    }
  }
}
