import 'package:dio/dio.dart';

import '../../../core/utils/auth_error_mapper.dart';
import 'dto/auth_dtos.dart';

/// Shared Dio-based client for GEM authentication backend endpoints.
///
/// Sends Firebase ID tokens via [tokenProvider] and parses backend error
/// responses into [BackendAuthFailure]. Never logs credentials or tokens.
class BackendApiClient {
  BackendApiClient({
    Dio? dio,
    String? baseUrl,
    this.tokenProvider,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
                responseType: ResponseType.json,
              ),
            ),
       _baseUrl = baseUrl ??
            const String.fromEnvironment(
              'API_BASE_URL',
              defaultValue: 'http://127.0.0.1:8787',
            );

  static const String _baseUrlOverride = String.fromEnvironment('API_BASE_URL');

  final Dio _dio;
  final String _baseUrl;
  final Future<String?> Function()? tokenProvider;

  String get baseUrl => _baseUrlOverride.isEmpty ? _baseUrl : _baseUrlOverride;

  Future<Map<String, String>> _authHeaders() async {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
    };
    final provider = tokenProvider;
    if (provider != null) {
      final token = await provider();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  BackendAuthFailure _failureFromResponse(Response<dynamic> response) {
    final messageKey =
        AuthErrorMapper.fromBackendCode(
          AuthErrorMapper.extractBackendErrorCode(response.data) ?? '',
        );
    return BackendAuthFailure(
      statusCode: response.statusCode,
      code: AuthErrorMapper.extractBackendErrorCode(response.data),
      messageKey: messageKey,
    );
  }

  /// `POST /api/auth/check-phone` — whether an E.164 phone is still available.
  Future<bool> checkPhone(String phoneE164) async {
    final response = await _dio.post<dynamic>(
      '$baseUrl/api/auth/check-phone',
      data: {'phone': phoneE164},
      options: Options(headers: await _authHeaders()),
    );
    if (response.statusCode != 200 || response.data is! Map) {
      throw _failureFromResponse(response);
    }
    return CheckPhoneResponse.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    ).available;
  }

  /// `POST /api/auth/resolve-phone` — maps a registered phone to its email.
  ///
  /// Returns `null` when the phone is not registered (generic 404 behavior).
  Future<String?> resolvePhone(String phoneE164) async {
    final response = await _dio.post<dynamic>(
      '$baseUrl/api/auth/resolve-phone',
      data: {'phone': phoneE164},
      options: Options(headers: await _authHeaders()),
    );
    if (response.statusCode == 404) {
      return null;
    }
    if (response.statusCode != 200 || response.data is! Map) {
      throw _failureFromResponse(response);
    }
    return ResolvePhoneResponse.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    ).email;
  }

  /// `POST /api/users/profile` — idempotent profile upsert (Firebase ID token).
  ///
  /// [nationality] and [dateOfBirth] (`YYYY-MM-DD`) are the Personal Info
  /// additions; both are optional so legacy callers keep working.
  Future<void> upsertProfile({
    required String name,
    String? phone,
    required String preferredLanguage,
    String? nationality,
    String? dateOfBirth,
  }) async {
    final response = await _dio.post<dynamic>(
      '$baseUrl/api/users/profile',
      data: {
        'name': name,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (nationality != null && nationality.isNotEmpty)
          'nationality': nationality,
        if (dateOfBirth != null && dateOfBirth.isNotEmpty)
          'dateOfBirth': dateOfBirth,
        'preferredLanguage': preferredLanguage,
      },
      options: Options(headers: await _authHeaders()),
    );
    if (response.statusCode != 200) {
      throw _failureFromResponse(response);
    }
  }

  /// `GET /api/users/me` — current profile and role (Firebase ID token).
  ///
  /// Returns `null` when no profile document exists yet.
  Future<UserProfileDto?> getMe() async {
    final response = await _dio.get<dynamic>(
      '$baseUrl/api/users/me',
      options: Options(headers: await _authHeaders()),
    );
    if (response.statusCode == 404) {
      return null;
    }
    if (response.statusCode != 200 || response.data is! Map) {
      throw _failureFromResponse(response);
    }
    final data = Map<String, dynamic>.from(response.data as Map);
    if (data['profile'] is! Map) {
      return null;
    }
    return UserProfileDto.fromJson(
      Map<String, dynamic>.from(data['profile'] as Map),
    );
  }
}
