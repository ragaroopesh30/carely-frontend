import 'package:hive_flutter/hive_flutter.dart';

class AuthService {
  static const String _boxName = "carely";
  static const String _tokenKey = "access_token";
  static const String _refreshTokenKey = "refresh_token";
  static const String _displayNameKey = "display_name";
  static const String _emailKey = "email";

  Box get _box => Hive.box(_boxName);

  Future<void> saveToken(String token) async {
    await _box.put(_tokenKey, token);
  }

  Future<void> saveRefreshToken(String token) async {
    await _box.put(_refreshTokenKey, token);
  }

  String? getToken() => _box.get(_tokenKey) as String?;

  String? getRefreshToken() => _box.get(_refreshTokenKey) as String?;

  bool get isSignedIn {
    final token = getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> saveUser({
    required String displayName,
    required String email,
  }) async {
    await _box.put(_displayNameKey, displayName);
    await _box.put(_emailKey, email);
  }

  String? getDisplayName() => _box.get(_displayNameKey) as String?;

  String? getEmail() => _box.get(_emailKey) as String?;

  /// First name only — what the home screen greets you with.
  String? getFirstName() {
    final name = getDisplayName()?.trim();
    if (name == null || name.isEmpty) return null;
    return name.split(RegExp(r'\s+')).first;
  }

  Future<void> logout() async {
    await _box.delete(_tokenKey);
    await _box.delete(_refreshTokenKey);
    await _box.delete(_displayNameKey);
    await _box.delete(_emailKey);
  }
}
