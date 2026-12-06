import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_state.dart';

import 'helpers/fake_auth_repository.dart';

const AuthUser _user = AuthUser(
  uid: 'uid-001',
  email: 'estudiante@unsaac.edu.pe',
  displayName: 'Estudiante UNSAAC',
);

void main() {
  group('Reto 1 - recuperación de contraseña', () {
    late FakeAuthRepository repository;

    setUp(() {
      repository = FakeAuthRepository();
    });

    blocTest<AuthBloc, AuthState>(
      'envía el correo y emite el mensaje genérico',
      build: () => AuthBloc(repository: repository),
      act: (bloc) => bloc.add(
        const AuthPasswordResetRequested(email: 'estudiante@unsaac.edu.pe'),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthUnauthenticated(message: AuthMessages.passwordResetSent),
      ],
      verify: (_) {
        expect(repository.resetEmails, ['estudiante@unsaac.edu.pe']);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'si el repositorio falla emite el error de dominio',
      build: () {
        repository.resetError = const AuthException(
          AuthFailureReason.network,
          AuthMessages.network,
        );
        return AuthBloc(repository: repository);
      },
      act: (bloc) => bloc.add(
        const AuthPasswordResetRequested(email: 'estudiante@unsaac.edu.pe'),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthUnauthenticated(message: AuthMessages.network),
      ],
    );
  });

  group('Reto 2 - nombre para mostrar', () {
    blocTest<AuthBloc, AuthState>(
      'actualiza el nombre sin perder el uid',
      build: () => AuthBloc(repository: FakeAuthRepository(user: _user)),
      seed: () => const AuthAuthenticated(_user),
      act: (bloc) => bloc.add(const AuthDisplayNameChanged('Rosa Quispe')),
      expect: () => [
        const AuthLoading(),
        AuthAuthenticated(_user.copyWith(displayName: 'Rosa Quispe')),
      ],
      verify: (bloc) {
        final state = bloc.state as AuthAuthenticated;

        expect(state.user.uid, _user.uid);
        expect(state.user.email, _user.email);
        expect(state.user.displayName, 'Rosa Quispe');
      },
    );

    blocTest<AuthBloc, AuthState>(
      'un nombre vacío no se guarda y conserva el anterior',
      build: () => AuthBloc(repository: FakeAuthRepository(user: _user)),
      seed: () => const AuthAuthenticated(_user),
      act: (bloc) => bloc.add(const AuthDisplayNameChanged('   ')),
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(
          _user,
          message: AuthMessages.invalidDisplayName,
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'si el repositorio falla conserva el usuario y muestra el mensaje',
      build: () => AuthBloc(
        repository: FakeAuthRepository(user: _user)
          ..updateNameError = const AuthException(
            AuthFailureReason.network,
            AuthMessages.network,
          ),
      ),
      seed: () => const AuthAuthenticated(_user),
      act: (bloc) => bloc.add(const AuthDisplayNameChanged('Rosa Quispe')),
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(_user, message: AuthMessages.network),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'sin sesión activa ignora el cambio de nombre',
      build: () => AuthBloc(repository: FakeAuthRepository()),
      seed: () => const AuthUnauthenticated(),
      act: (bloc) => bloc.add(const AuthDisplayNameChanged('Rosa Quispe')),
      expect: () => <AuthState>[],
    );
  });

  group('Reto 3 - sesión expirada', () {
    late StreamController<AuthUser?> controller;

    setUp(() {
      controller = StreamController<AuthUser?>();
    });

    tearDown(() => controller.close());

    blocTest<AuthBloc, AuthState>(
      'una sesión que desaparece sin cierre voluntario se marca expirada',
      build: () => AuthBloc(
        repository: FakeAuthRepository(stream: controller.stream),
      ),
      act: (bloc) async {
        bloc.add(const AuthStarted());
        await Future<void>.delayed(Duration.zero);
        controller.add(_user);
        await Future<void>.delayed(Duration.zero);
        controller.add(null);
      },
      wait: const Duration(milliseconds: 20),
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(_user),
        const AuthUnauthenticated(
          message: AuthMessages.sessionExpired,
          sessionExpired: true,
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'un cierre voluntario NO se confunde con una expiración',
      build: () => AuthBloc(
        repository: FakeAuthRepository(
          user: _user,
          stream: controller.stream,
          onSignOut: () => controller.add(null),
        ),
      ),
      act: (bloc) async {
        bloc.add(const AuthStarted());
        await Future<void>.delayed(Duration.zero);
        controller.add(_user);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AuthLogoutRequested());
      },
      wait: const Duration(milliseconds: 20),
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(_user),
        const AuthLoading(),
        const AuthUnauthenticated(),
      ],
    );
  });
}
