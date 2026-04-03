import 'package:safe_place/features/auth/domain/models/app_user.dart';
import 'package:safe_place/features/auth/domain/repositories/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository()
    : _accounts = {
        'demo@safeplace.app': _StoredAccount(
          user: const AppUser(
            id: 'safe-demo',
            name: 'Camila',
            email: 'demo@safeplace.app',
          ),
          password: 'SafePlace123',
        ),
      };

  final Map<String, _StoredAccount> _accounts;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));

    final normalizedEmail = email.trim().toLowerCase();
    final account = _accounts[normalizedEmail];

    if (account == null || account.password != password) {
      throw const AuthFailure('Correo o contrasena incorrectos.');
    }

    return account.user;
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 850));

    final normalizedEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(normalizedEmail)) {
      throw const AuthFailure('Ese correo ya esta registrado.');
    }

    final user = AppUser(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      email: normalizedEmail,
    );

    _accounts[normalizedEmail] = _StoredAccount(user: user, password: password);

    return user;
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;
}

class _StoredAccount {
  const _StoredAccount({required this.user, required this.password});

  final AppUser user;
  final String password;
}
