import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../core/services/guest_session_service.dart';
import '../../features/auth/data/backend_api_client.dart';
import '../../features/auth/data/firebase_auth_data_source.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/domain/auth_repository_impl.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/booking/services/booking_api_service.dart';

final GetIt getIt = GetIt.instance;

/// Registers application-level services and dependencies.
Future<void> setupServiceLocator() async {
  if (getIt.isRegistered<Dio>()) {
    return;
  }

  getIt.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        responseType: ResponseType.json,
      ),
    ),
  );

  getIt.registerLazySingleton<FirebaseAuthDataSource>(
    FirebaseAuthDataSource.new,
  );

  getIt.registerLazySingleton<GuestSessionService>(GuestSessionService.new);

  getIt.registerLazySingleton<BackendApiClient>(
    () => BackendApiClient(
      dio: getIt<Dio>(),
      tokenProvider: () => getIt<FirebaseAuthDataSource>().currentIdToken(),
    ),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      firebaseAuth: getIt<FirebaseAuthDataSource>(),
      apiClient: getIt<BackendApiClient>(),
    ),
  );

  getIt.registerLazySingleton<AuthCubit>(
    () => AuthCubit(
      repository: getIt<AuthRepository>(),
      guestSession: getIt<GuestSessionService>(),
    ),
  );

  // Regular ticket booking flow used by the Home screen and the Booking
  // bottom navigation route.
  getIt.registerLazySingleton<BookingApiService>(
    () => BookingApiService(
      dio: getIt<Dio>(),
      tokenProvider: () async {
        try {
          return await getIt<FirebaseAuthDataSource>()
              .currentIdToken(forceRefresh: true);
        } catch (_) {
          return null;
        }
      },
    ),
  );
}
