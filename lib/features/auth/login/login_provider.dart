import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'login_controller.dart';
import 'login_state.dart';
import 'repository/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final loginControllerProvider =
    StateNotifierProvider<LoginController, LoginState>((ref) {
  return LoginController(
    ref.read(authRepositoryProvider),
  );
});