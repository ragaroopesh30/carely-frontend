import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/services/auth_service.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';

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
}
