import 'package:dio/dio.dart';

import '../services/auth_service.dart';

class ApiClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: "http://127.0.0.1:8000",
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        "Content-Type": "application/json",
      },
    ),
  )
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = AuthService().getToken();

          if (token != null && token.isNotEmpty) {
            options.headers["Authorization"] = "Bearer $token";
          }

          print("==================================");
          print("REQUEST: ${options.method} ${options.path}");
          print("Headers: ${options.headers}");
          print("Body: ${options.data}");
          print("==================================");

          handler.next(options);
        },

        onResponse: (response, handler) {
          print("==================================");
          print("RESPONSE: ${response.statusCode}");
          print(response.data);
          print("==================================");

          handler.next(response);
        },

        onError: (error, handler) {
          print("==================================");
          print("ERROR: ${error.response?.statusCode}");
          print(error.response?.data);
          print("==================================");

          handler.next(error);
        },
      ),
    );
}