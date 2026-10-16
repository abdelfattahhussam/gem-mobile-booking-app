import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/features/auth/data/backend_api_client.dart';

void main() {
  group('BackendApiClient endpoint routing', () {
    const testBaseUrl = 'https://gem.example.com';
    late Dio dio;
    late BackendApiClient client;
    String? requestedPath;
    String? requestedMethod;
    dynamic responseBody;
    int responseStatusCode = 200;

    setUp(() {
      dio = Dio();
      requestedPath = null;
      requestedMethod = null;
      responseStatusCode = 200;
      responseBody = <String, dynamic>{};

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requestedPath = options.path;
            requestedMethod = options.method;
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: responseStatusCode,
                data: responseBody,
              ),
            );
          },
        ),
      );

      client = BackendApiClient(
        dio: dio,
        baseUrl: testBaseUrl,
        tokenProvider: () async => 'test-firebase-token',
      );
    });

    test('checkPhone targets $testBaseUrl/api/auth/check-phone', () async {
      responseBody = {'available': true};

      final available = await client.checkPhone('+201011108368');

      expect(available, isTrue);
      expect(requestedMethod, 'POST');
      expect(requestedPath, '$testBaseUrl/api/auth/check-phone');
      expect(requestedPath, isNot(contains('/api/api/')));
    });

    test('resolvePhone targets $testBaseUrl/api/auth/resolve-phone', () async {
      responseBody = {'email': 'user@gem.gov.eg'};

      final email = await client.resolvePhone('+201011108368');

      expect(email, 'user@gem.gov.eg');
      expect(requestedMethod, 'POST');
      expect(requestedPath, '$testBaseUrl/api/auth/resolve-phone');
      expect(requestedPath, isNot(contains('/api/api/')));
    });

    test('upsertProfile targets $testBaseUrl/api/users/profile', () async {
      responseBody = {'ok': true};

      await client.upsertProfile(
        name: 'Hanna Schleifer',
        phone: '+201011108368',
        preferredLanguage: 'ar',
      );

      expect(requestedMethod, 'POST');
      expect(requestedPath, '$testBaseUrl/api/users/profile');
      expect(requestedPath, isNot(contains('/api/api/')));
    });

    test('getMe targets $testBaseUrl/api/users/me', () async {
      responseBody = {
        'profile': {
          'uid': 'user-123',
          'name': 'Hanna Schleifer',
          'phone': '+201011108368',
          'role': 'visitor',
          'preferredLanguage': 'ar',
        },
      };

      final me = await client.getMe();

      expect(me, isNotNull);
      expect(me?.uid, 'user-123');
      expect(requestedMethod, 'GET');
      expect(requestedPath, '$testBaseUrl/api/users/me');
      expect(requestedPath, isNot(contains('/api/api/')));
    });
  });
}
