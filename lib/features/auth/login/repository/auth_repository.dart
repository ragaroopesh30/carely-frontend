import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/services/auth_service.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/register_request.dart';

final _log = Logger();

class AuthRepository {
  Future<LoginResponse> login(LoginRequest request) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/login',
        data: request.toJson(),
      );

      final loginResponse = LoginResponse.fromJson(response.data);

      // Save the JWT plus enough of the profile for the home screen to greet
      // the user by name without another round trip.
      final auth = AuthService();
      await auth.saveToken(loginResponse.accessToken);
      await auth.saveRefreshToken(loginResponse.refreshToken);
      await auth.saveUser(
        displayName: loginResponse.user.displayName,
        email: loginResponse.user.email,
      );

      return loginResponse;
    } on DioException catch (e) {
      _log.e(
        'Login failed',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }

  /// Registration does not return tokens — sign the new user in right after
  /// so they land in their space without retyping their password.
  Future<LoginResponse> register(RegisterRequest request) async {
    try {
      await ApiClient.dio.post('/auth/register', data: request.toJson());

      return await login(
        LoginRequest(email: request.email, password: request.password),
      );
    } on DioException catch (e) {
      _log.e(
        'Registration failed',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }
}
