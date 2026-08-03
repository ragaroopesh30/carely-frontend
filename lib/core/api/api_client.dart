import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../services/auth_service.dart';

class ApiClient {
  static final Dio dio = _build();

  /// A plain client for the refresh call itself, so a failed refresh never
  /// recurses back into this same interceptor.
  static final Dio _refreshDio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {"Content-Type": "application/json"},
    ),
  );

  /// Coalesces concurrent 401s into a single /auth/refresh call instead of
  /// racing several at once.
  static Future<String?>? _refreshing;

  static Dio _build() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          "Content-Type": "application/json",
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = AuthService().getToken();

          if (token != null && token.isNotEmpty) {
            options.headers["Authorization"] = "Bearer $token";
          }

          handler.next(options);
        },
        onResponse: (response, handler) {
          handler.next(response);
        },
        onError: (error, handler) async {
          final alreadyRetried = error.requestOptions.extra['retried'] == true;
          final refreshToken = AuthService().getRefreshToken();

          if (error.response?.statusCode != 401 ||
              alreadyRetried ||
              refreshToken == null ||
              refreshToken.isEmpty) {
            handler.next(error);
            return;
          }

          final newAccessToken = await _refreshAccessToken(refreshToken);

          if (newAccessToken == null) {
            // The refresh token is dead too — nothing left to try silently.
            await AuthService().logout();
            handler.next(error);
            return;
          }

          final retryOptions = error.requestOptions
            ..headers["Authorization"] = "Bearer $newAccessToken"
            ..extra['retried'] = true;

          try {
            handler.resolve(await dio.fetch(retryOptions));
          } on DioException catch (retryError) {
            handler.next(retryError);
          }
        },
      ),
    );

    return dio;
  }

  static Future<String?> _refreshAccessToken(String refreshToken) {
    return _refreshing ??= _performRefresh(
      refreshToken,
    ).whenComplete(() => _refreshing = null);
  }

  static Future<String?> _performRefresh(String refreshToken) async {
    try {
      final response = await _refreshDio.post(
        '/auth/refresh',
        data: {"refresh_token": refreshToken},
      );

      final accessToken = response.data["access_token"] as String?;

      if (accessToken != null && accessToken.isNotEmpty) {
        await AuthService().saveToken(accessToken);
      }

      return accessToken;
    } on DioException {
      return null;
    }
  }
}
