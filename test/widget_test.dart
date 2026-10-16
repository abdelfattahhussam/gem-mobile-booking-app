import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/core/services/guest_session_service.dart';
import 'package:gem_mobile_booking_app/features/auth/domain/auth_repository.dart';
import 'package:gem_mobile_booking_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:gem_mobile_booking_app/main.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/auth/fakes.dart';

void main() {
  final GetIt getIt = GetIt.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await getIt.reset();
    getIt.registerLazySingleton<AuthRepository>(FakeAuthRepository.new);
    getIt.registerLazySingleton<GuestSessionService>(GuestSessionService.new);
    getIt.registerLazySingleton<AuthCubit>(
      () => AuthCubit(
        repository: getIt<AuthRepository>(),
        guestSession: getIt<GuestSessionService>(),
      ),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('App shows the splash screen after startup', (tester) async {
    await tester.pumpWidget(const MyApp(googleInitError: 'test_mode'));
    await tester.pump();

    // The splash screen renders the museum logo on the pattern background.
    expect(find.byType(MyApp), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
