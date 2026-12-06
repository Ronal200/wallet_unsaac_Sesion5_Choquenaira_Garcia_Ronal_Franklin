import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';

import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_state.dart';

/// Bloc que gobierna la sesión del usuario.
///
/// Escucha el stream del repositorio para reflejar la sesión persistida
/// y traduce las operaciones de acceso a estados que la interfaz puede mostrar.
///
/// Distingue dos formas de perder la sesión (Reto 3):
/// - cierre voluntario: el usuario pidió [AuthLogoutRequested];
/// - expiración: el stream emite `null` habiendo una sesión y sin cierre
///   voluntario (token vencido, cuenta deshabilitada o eliminada, etc.).
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this._repository}) : super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginRequested>(_onLogin);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthPasswordResetRequested>(_onPasswordReset);
    on<AuthDisplayNameChanged>(_onDisplayNameChanged);
  }

  final AuthRepository _repository;

  /// Hubo una sesión activa desde la última vez que se perdió.
  bool _hadSession = false;

  /// El usuario pidió cerrar sesión y todavía no volvió a autenticarse.
  bool _voluntaryLogout = false;

  Future<void> _onStarted(
    AuthStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      await emit.forEach<AuthUser?>(
        _repository.authStateChanges(),
        onData: _stateForUser,
      );
    } on AuthException catch (error) {
      if (emit.isDone) return;
      emit(AuthUnauthenticated(message: error.message));
    } on Exception {
      if (emit.isDone) return;
      emit(const AuthUnauthenticated(message: AuthMessages.network));
    }
  }

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;

    emit(const AuthLoading());

    try {
      final user = await _repository.signIn(
        email: event.email,
        password: event.password,
      );

      _markSessionStarted();

      if (emit.isDone) return;

      emit(AuthAuthenticated(user));
    } on AuthException catch (error) {
      if (emit.isDone) return;

      emit(AuthUnauthenticated(message: error.message));
    } on Exception {
      if (emit.isDone) return;

      emit(const AuthUnauthenticated(message: AuthMessages.unknown));
    }
  }

  Future<void> _onRegister(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;

    emit(const AuthLoading());

    try {
      final user = await _repository.register(
        email: event.email,
        password: event.password,
      );

      _markSessionStarted();

      if (emit.isDone) return;

      emit(AuthAuthenticated(user));
    } on AuthException catch (error) {
      if (emit.isDone) return;

      emit(AuthUnauthenticated(message: error.message));
    } on Exception {
      if (emit.isDone) return;

      emit(const AuthUnauthenticated(message: AuthMessages.unknown));
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;

    final previous = state;

    // Se marca ANTES de cerrar: el `null` que emitirá el stream
    // no debe interpretarse como expiración.
    _voluntaryLogout = true;

    emit(const AuthLoading());

    try {
      await _repository.signOut();

      _hadSession = false;

      if (emit.isDone) return;

      emit(const AuthUnauthenticated());
    } on AuthException catch (error) {
      _voluntaryLogout = false;
      _restoreAfterLogoutFailure(emit, previous, error.message);
    } on Exception {
      _voluntaryLogout = false;
      _restoreAfterLogoutFailure(emit, previous, AuthMessages.unknown);
    }
  }

  /// Reto 1: recuperación de contraseña.
  ///
  /// El resultado es el mismo exista o no el correo: un mensaje genérico.
  Future<void> _onPasswordReset(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;

    emit(const AuthLoading());

    try {
      await _repository.sendPasswordResetEmail(event.email);

      if (emit.isDone) return;

      emit(const AuthUnauthenticated(message: AuthMessages.passwordResetSent));
    } on AuthException catch (error) {
      if (emit.isDone) return;

      emit(AuthUnauthenticated(message: error.message));
    } on Exception {
      if (emit.isDone) return;

      emit(const AuthUnauthenticated(message: AuthMessages.unknown));
    }
  }

  /// Reto 2: cambia el nombre y emite un estado autenticado nuevo.
  ///
  /// Firebase no vuelve a emitir en `authStateChanges` al cambiar el perfil,
  /// por eso el bloc emite el usuario actualizado por su cuenta.
  /// Si falla, se conserva el usuario y se informa el motivo.
  Future<void> _onDisplayNameChanged(
    AuthDisplayNameChanged event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;

    if (current is! AuthAuthenticated) return;

    emit(const AuthLoading());

    try {
      final updated = await _repository.updateDisplayName(event.name);

      if (emit.isDone) return;

      emit(AuthAuthenticated(updated));
    } on AuthException catch (error) {
      if (emit.isDone) return;

      emit(AuthAuthenticated(current.user, message: error.message));
    } on Exception {
      if (emit.isDone) return;

      emit(AuthAuthenticated(current.user, message: AuthMessages.unknown));
    }
  }

  AuthState _stateForUser(AuthUser? user) {
    if (user != null) {
      _markSessionStarted();
      return AuthAuthenticated(user);
    }

    final expired = _hadSession && !_voluntaryLogout;

    _hadSession = false;

    return expired
        ? const AuthUnauthenticated(
            message: AuthMessages.sessionExpired,
            sessionExpired: true,
          )
        : const AuthUnauthenticated();
  }

  void _markSessionStarted() {
    _hadSession = true;
    _voluntaryLogout = false;
  }

  void _restoreAfterLogoutFailure(
    Emitter<AuthState> emit,
    AuthState previous,
    String message,
  ) {
    if (emit.isDone) return;

    if (previous is AuthAuthenticated) {
      emit(AuthAuthenticated(previous.user, message: message));
    } else {
      emit(AuthUnauthenticated(message: message));
    }
  }
}
