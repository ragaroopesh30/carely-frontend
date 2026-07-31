import 'package:hive_flutter/hive_flutter.dart';

class AuthService {
  static const String _boxName = "carely";
  static const String _tokenKey = "access_token";

  Future<void> saveToken(String token) async {
    final box = Hive.box(_boxName);
    await box.put(_tokenKey, token);
  }

  String? getToken() {
    final box = Hive.box(_boxName);
    return box.get(_tokenKey);
  }

  Future<void> logout() async {
    final box = Hive.box(_boxName);
    await box.delete(_tokenKey);
  }
}