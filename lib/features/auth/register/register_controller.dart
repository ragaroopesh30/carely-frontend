import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../login/models/login_response.dart';
import '../login/models/register_request.dart';
import '../login/repository/auth_repository.dart';
import 'register_state.dart';

class RegisterController extends StateNotifier<RegisterState> {
  RegisterController(this._repository) : super(const RegisterState());

  final AuthRepository _repository;

  Future<LoginResponse?> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _repository.register(
        RegisterRequest(
          email: email,
          password: password,
          displayName: displayName,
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
