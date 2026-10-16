import 'package:shared_preferences/shared_preferences.dart';

/// Persists the temporary guest-browsing flag.
///
/// Guest mode never bypasses authentication requirements for booking,
/// payment, or other protected operations.
class GuestSessionService {
  static const String _guestKey = 'auth_guest_mode';

  Future<bool> isGuest() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_guestKey) ?? false;
  }

  Future<void> setGuest(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_guestKey, value);
  }

  Future<void> clear() => setGuest(false);
}
