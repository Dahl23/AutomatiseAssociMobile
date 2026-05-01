import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/database/providers.dart';
import '../../../../core/error/app_exception.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/entities/auth_snapshot.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final database = ref.watch(appLocalDatabaseProvider);
  return AuthRepository(database.secureStorage);
});

final authControllerProvider = ChangeNotifierProvider<AuthController>((ref) {
  final controller = AuthController(ref.watch(authRepositoryProvider));
  controller.load();
  return controller;
});

class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;

  AuthSnapshot _snapshot = AuthSnapshot.empty;
  bool _isLoading = true;
  String? _errorMessage;

  AuthSnapshot get snapshot => _snapshot;
  bool get isLoading => _isLoading;
  bool get hasAccount => _snapshot.hasAccount;
  bool get isAuthenticated => _snapshot.isAuthenticated;
  String? get email => _snapshot.email;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _snapshot = await _repository.load();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> register({
    required String email,
    required String password,
    required String pin,
  }) async {
    return _run(() async {
      await _repository.register(email: email, password: password, pin: pin);
      _snapshot = await _repository.load();
      return true;
    });
  }

  Future<bool> loginWithPassword({
    required String email,
    required String password,
  }) async {
    return _run(() async {
      final success = await _repository.loginWithPassword(
        email: email,
        password: password,
      );
      if (!success) {
        _errorMessage = 'Email ou mot de passe incorrect.';
        notifyListeners();
        return false;
      }
      _snapshot = await _repository.load();
      return true;
    });
  }

  Future<bool> loginWithPin(String pin) async {
    return _run(() async {
      final success = await _repository.loginWithPin(pin);
      if (!success) {
        _errorMessage = 'PIN incorrect.';
        notifyListeners();
        return false;
      }
      _snapshot = await _repository.load();
      return true;
    });
  }

  Future<void> logout() async {
    await _repository.logout();
    _snapshot = await _repository.load();
    notifyListeners();
  }

  Future<bool> _run(Future<bool> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await action();
      _isLoading = false;
      notifyListeners();
      return result;
    } on AppException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Une erreur est survenue.';
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }
}
