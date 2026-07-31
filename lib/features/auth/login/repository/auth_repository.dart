import 'package:dio/dio.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/services/auth_service.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';

class AuthRepository {
  Future<LoginResponse> login(LoginRequest request) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/login',
        data: request.toJson(),
      );

      final loginResponse = LoginResponse.fromJson(response.data);

      // Save the JWT token
      await AuthService().saveToken(loginResponse.accessToken);

      return loginResponse;
    } on DioException catch (e) {
      print("============== DIO ERROR ==============");
      print("Type: ${e.type}");
      print("Message: ${e.message}");
      print("Status Code: ${e.response?.statusCode}");
      print("Response: ${e.response?.data}");
      print("=======================================");

      rethrow;
    }
  }
}