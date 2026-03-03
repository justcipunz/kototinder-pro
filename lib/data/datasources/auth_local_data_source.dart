import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthLocalDataSource {
  static const String _usersKey = 'auth_users';
  static const String _currentUserEmailKey = 'auth_current_user_email';

  final FlutterSecureStorage _storage;

  AuthLocalDataSource({
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? const FlutterSecureStorage();

  Future<bool> isRegistered() async {
    final users = await _readUsers();
    return users.isNotEmpty;
  }

  Future<void> saveCredentials({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _readUsers();

    users.add({
      'email': normalizedEmail,
      'password': password,
    });

    await _writeUsers(users);
  }

  Future<bool> isEmailAlreadyRegistered(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _readUsers();

    return users.any((user) => user['email'] == normalizedEmail);
  }

  Future<bool> validateCredentials({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _readUsers();

    return users.any(
      (user) =>
          user['email'] == normalizedEmail &&
          user['password'] == password,
    );
  }

  Future<void> setCurrentUserEmail(String? email) async {
    if (email == null || email.isEmpty) {
      await _storage.delete(key: _currentUserEmailKey);
      return;
    }

    await _storage.write(
      key: _currentUserEmailKey,
      value: email.trim().toLowerCase(),
    );
  }

  Future<String?> getCurrentUserEmail() async {
    return _storage.read(key: _currentUserEmailKey);
  }

  Future<bool> isLoggedIn() async {
    final currentUserEmail = await getCurrentUserEmail();
    return currentUserEmail != null && currentUserEmail.isNotEmpty;
  }

  Future<void> logout() async {
    await _storage.delete(key: _currentUserEmailKey);
  }

  Future<List<Map<String, String>>> _readUsers() async {
    final raw = await _storage.read(key: _usersKey);

    if (raw == null || raw.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(raw);

    if (decoded is! List) {
      return [];
    }

    return decoded
        .whereType<Map>()
        .map(
          (item) {
            final email = (item['email'] ?? '').toString();
            final password = (item['password'] ?? '').toString();

            return {
              'email': email,
              'password': password,
            };
          },
        )
        .where(
          (item) => (item['email'] ?? '').isNotEmpty &&
              (item['password'] ?? '').isNotEmpty,
        )
        .toList();
  }

  Future<void> _writeUsers(List<Map<String, String>> users) async {
    await _storage.write(
      key: _usersKey,
      value: jsonEncode(users),
    );
  }
}