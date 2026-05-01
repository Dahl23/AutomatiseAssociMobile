import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/auth_snapshot.dart';

class AuthRepository {
  AuthRepository(this._storage, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  static const _hasAccountKey = 'admin_has_account';
  static const _emailKey = 'admin_email';
  static const _passwordHashKey = 'admin_password_hash';
  static const _passwordSaltKey = 'admin_password_salt';
  static const _pinHashKey = 'admin_pin_hash';
  static const _pinSaltKey = 'admin_pin_salt';
  static const _sessionKey = 'admin_session_active';

  final FlutterSecureStorage _storage;
  final Uuid _uuid;

  Future<AuthSnapshot> load() async {
    final hasAccount = await _storage.read(key: _hasAccountKey) == 'true';
    final sessionActive = await _storage.read(key: _sessionKey) == 'true';
    final email = await _storage.read(key: _emailKey);

    return AuthSnapshot(
      hasAccount: hasAccount,
      isAuthenticated: hasAccount && sessionActive,
      email: email,
    );
  }

  Future<void> register({
    required String email,
    required String password,
    required String pin,
  }) async {
    final hasAccount = await _storage.read(key: _hasAccountKey) == 'true';
    if (hasAccount) {
      throw const AppException('Un compte administrateur existe deja.');
    }

    final passwordSalt = _uuid.v4();
    final pinSalt = _uuid.v4();

    await Future.wait([
      _storage.write(key: _hasAccountKey, value: 'true'),
      _storage.write(key: _emailKey, value: email.trim().toLowerCase()),
      _storage.write(key: _passwordSaltKey, value: passwordSalt),
      _storage.write(
        key: _passwordHashKey,
        value: _hash(password, passwordSalt),
      ),
      _storage.write(key: _pinSaltKey, value: pinSalt),
      _storage.write(key: _pinHashKey, value: _hash(pin, pinSalt)),
      _storage.write(key: _sessionKey, value: 'true'),
    ]);
  }

  Future<bool> loginWithPassword({
    required String email,
    required String password,
  }) async {
    final storedEmail = await _storage.read(key: _emailKey);
    final passwordSalt = await _storage.read(key: _passwordSaltKey);
    final passwordHash = await _storage.read(key: _passwordHashKey);
    if (storedEmail == null || passwordSalt == null || passwordHash == null) {
      return false;
    }

    final emailMatches = storedEmail == email.trim().toLowerCase();
    final passwordMatches = _hash(password, passwordSalt) == passwordHash;
    if (emailMatches && passwordMatches) {
      await _storage.write(key: _sessionKey, value: 'true');
      return true;
    }
    return false;
  }

  Future<bool> loginWithPin(String pin) async {
    final pinSalt = await _storage.read(key: _pinSaltKey);
    final pinHash = await _storage.read(key: _pinHashKey);
    if (pinSalt == null || pinHash == null) {
      return false;
    }

    if (_hash(pin, pinSalt) == pinHash) {
      await _storage.write(key: _sessionKey, value: 'true');
      return true;
    }
    return false;
  }

  Future<void> logout() {
    return _storage.write(key: _sessionKey, value: 'false');
  }

  String _hash(String value, String salt) {
    final bytes = utf8.encode('$salt:$value');
    return sha256.convert(bytes).toString();
  }
}
