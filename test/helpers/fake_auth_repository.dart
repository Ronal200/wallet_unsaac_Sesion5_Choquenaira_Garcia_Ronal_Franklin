import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/rules/display_name_rules.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    AuthUser? user,
    this.stream,
    this.signInResult,
    this.registerResult,
    this.onSignOut,
  }) : _currentUser = user;

  AuthUser? _currentUser;

  final Stream<AuthUser?>? stream;

  final AuthUser? signInResult;
  final AuthUser? registerResult;

  /// Se ejecuta al cerrar sesión; permite simular el `null` del stream.
  final void Function()? onSignOut;

  AuthException? signInError;
  AuthException? registerError;
  AuthException? signOutError;
  AuthException? resetError;
  AuthException? updateNameError;

  /// Correos para los que se pidió recuperación.
  final List<String> resetEmails = <String>[];

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> authStateChanges() {
    return stream ?? Stream<AuthUser?>.value(_currentUser);
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    if (signInError != null) throw signInError!;

    final user = signInResult;
    if (user == null) {
      throw const AuthException(
        AuthFailureReason.invalidCredentials,
        AuthMessages.invalidCredentials,
      );
    }

    _currentUser = user;
    return user;
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    if (registerError != null) throw registerError!;

    final user = registerResult;
    if (user == null) {
      throw const AuthException(
        AuthFailureReason.unknown,
        AuthMessages.unknown,
      );
    }

    _currentUser = user;
    return user;
  }

  @override
  Future<void> signOut() async {
    if (signOutError != null) throw signOutError!;

    _currentUser = null;
    onSignOut?.call();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (resetError != null) throw resetError!;

    resetEmails.add(email);
  }

  @override
  Future<AuthUser> updateDisplayName(String name) async {
    if (updateNameError != null) throw updateNameError!;

    final normalized = DisplayNameRules.validated(name);
    final current = _currentUser;

    if (current == null) {
      throw const AuthException(
        AuthFailureReason.sessionExpired,
        AuthMessages.sessionExpired,
      );
    }

    final updated = current.copyWith(displayName: normalized);
    _currentUser = updated;

    return updated;
  }
}
