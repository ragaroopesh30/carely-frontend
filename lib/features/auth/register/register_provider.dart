import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../login/login_provider.dart';
import 'register_controller.dart';
import 'register_state.dart';

final registerControllerProvider =
    StateNotifierProvider<RegisterController, RegisterState>((ref) {
  return RegisterController(
    ref.read(authRepositoryProvider),
  );
});
