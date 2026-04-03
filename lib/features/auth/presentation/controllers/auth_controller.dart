import 'package:flutter/foundation.dart';
import 'package:safe_place/features/auth/data/mock_auth_repository.dart';
import 'package:safe_place/features/auth/domain/models/app_user.dart';
import 'package:safe_place/features/auth/domain/repositories/auth_repository.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._authRepository);

  final AuthRepository _authRepository;

  AppUser? _currentUser;
  bool _isSubmitting = false;
  String? _errorMessage;

  AppUser? get currentUser => _currentUser;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<bool> signIn({required String email, required String password}) async {
    return _runAction(
      () => _authRepository.signIn(email: email, password: password),
    );
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    return _runAction(
      () =>
          _authRepository.signUp(name: name, email: email, password: password),
    );
  }

  Future<void> signOut() async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    await _authRepository.signOut();
    _currentUser = null;
    _isSubmitting = false;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }

    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _runAction(Future<AppUser> Function() action) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await action();
      return true;
    } on AuthFailure catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Ocurrio un problema inesperado. Intenta nuevamente.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
