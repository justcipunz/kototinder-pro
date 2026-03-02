import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthLocalDataSource {
  static const _emailKey = 'auth_email';
  static const _passwordKey = 'auth_password';
  static const _isLoggedInKey = 'auth_is_logged_in';

  final FlutterSecureStorage _storage;

  AuthLocalDataSource({
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? const FlutterSecureStorage();

  Future<bool> isRegistered() async {
    final email = await _storage.read(key: _emailKey);
    final password = await _storage.read(key: _passwordKey);
    return email != null && password != null;
  }

  Future<void> saveCredentials({
    required String email,
    required String password,
  }) async {
    await _storage.write(key: _emailKey, value: email);
    await _storage.write(key: _passwordKey, value: password);
  }

  Future<bool> validateCredentials({
    required String email,
    required String password,
  }) async {
    final savedEmail = await _storage.read(key: _emailKey);
    final savedPassword = await _storage.read(key: _passwordKey);

    return savedEmail == email && savedPassword == password;
  }

  Future<void> setLoggedIn(bool value) async {
    await _storage.write(key: _isLoggedInKey, value: value.toString());
  }

  Future<bool> isLoggedIn() async {
    final value = await _storage.read(key: _isLoggedInKey);
    return value == 'true';
  }

  Future<void> logout() async {
    await setLoggedIn(false);
  }
}