import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'login_state.dart';
import 'models/login_request.dart';
import 'models/login_response.dart';
import 'repository/auth_repository.dart';

class LoginController extends StateNotifier<LoginState> {
  LoginController(this._repository) : super(const LoginState());

  final AuthRepository _repository;

  Future<LoginResponse?> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _repository.login(
        LoginRequest(
          email: email,
          password: password,
        ),
      );

      state = state.copyWith(isLoading: false);

      return response;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      return null;
    }
  }
}