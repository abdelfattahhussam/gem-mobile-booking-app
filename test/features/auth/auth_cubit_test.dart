import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/core/services/guest_session_service.dart';
import 'package:gem_mobile_booking_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  late FakeAuthRepository repository;
  late GuestSessionService guestSession;
  late AuthCubit cubit;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = FakeAuthRepository();
    guestSession = GuestSessionService();
    cubit = AuthCubit(repository: repository, guestSession: guestSession);
  });

  tearDown(() async {
    await cubit.close();
  });

  test('starts unauthenticated without a Firebase user or guest flag',
      () async {
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.status, AuthStatus.unauthenticated);
  });

  test('continueAsGuest enables guest mode', () async {
    await cubit.continueAsGuest();
    expect(cubit.state.status, AuthStatus.guest);
    expect(await guestSession.isGuest(), isTrue);
  });

  test('signOut clears the guest flag', () async {
    await cubit.continueAsGuest();
    await cubit.signOut();
    expect(cubit.state.status, AuthStatus.unauthenticated);
    expect(await guestSession.isGuest(), isFalse);
  });

  test('restores guest mode from storage on startup', () async {
    await guestSession.setGuest(true);
    final fresh = AuthCubit(repository: repository, guestSession: guestSession);
    await Future<void>.delayed(Duration.zero);
    expect(fresh.state.status, AuthStatus.guest);
    await fresh.close();
  });
}
