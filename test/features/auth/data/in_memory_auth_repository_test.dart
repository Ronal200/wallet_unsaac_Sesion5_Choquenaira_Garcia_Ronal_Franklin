import 'package:flutter_test/flutter_test.dart';

import 'package:wallet_unsaac/core/config/demo_credentials.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';

Future<InMemoryAuthRepository> _signedIn() async {
  final repository = InMemoryAuthRepository(latency: Duration.zero);

  await repository.signIn(
    email: DemoCredentials.email,
    password: DemoCredentials.password,
  );

  return repository;
}

Matcher _throwsReason(AuthFailureReason reason) => throwsA(
      isA<AuthException>().having((e) => e.reason, 'reason', reason),
    );

void main() {
  group('InMemoryAuthRepository - nombre para mostrar (Reto 2)', () {
    test('cambia el nombre y conserva uid y correo', () async {
      final repository = await _signedIn();
      final before = repository.currentUser!;

      final updated = await repository.updateDisplayName('Rosa Quispe');

      expect(updated.uid, before.uid);
      expect(updated.email, before.email);
      expect(updated.displayName, 'Rosa Quispe');
      expect(repository.currentUser, updated);
    });

    test('recorta y colapsa los espacios del nombre', () async {
      final repository = await _signedIn();

      final updated = await repository.updateDisplayName('  Rosa   Quispe ');

      expect(updated.displayName, 'Rosa Quispe');
    });

    test('un nombre vacío se rechaza y conserva el anterior', () async {
      final repository = await _signedIn();
      final before = repository.currentUser!.displayName;

      await expectLater(
        repository.updateDisplayName('   '),
        _throwsReason(AuthFailureReason.invalidDisplayName),
      );

      expect(repository.currentUser!.displayName, before);
    });

    test('sin sesión lanza sessionExpired', () async {
      final repository = InMemoryAuthRepository(latency: Duration.zero);

      await expectLater(
        repository.updateDisplayName('Rosa'),
        _throwsReason(AuthFailureReason.sessionExpired),
      );
    });
  });

  group('InMemoryAuthRepository - recuperación (Reto 1)', () {
    test('responde igual para un correo registrado y uno inexistente',
        () async {
      final repository = InMemoryAuthRepository(latency: Duration.zero);

      await repository.sendPasswordResetEmail(DemoCredentials.email);
      await repository.sendPasswordResetEmail('nadie@unsaac.edu.pe');

      expect(repository.passwordResetRequests, [
        DemoCredentials.email,
        'nadie@unsaac.edu.pe',
      ]);
    });

    test('un correo con formato inválido lanza invalidEmail', () async {
      final repository = InMemoryAuthRepository(latency: Duration.zero);

      await expectLater(
        repository.sendPasswordResetEmail('no-es-correo'),
        _throwsReason(AuthFailureReason.invalidEmail),
      );
    });
  });

  group('InMemoryAuthRepository - expiración (Reto 3)', () {
    test('expireSession emite null en el stream de sesión', () async {
      final repository = InMemoryAuthRepository(latency: Duration.zero);
      final events = <AuthUser?>[];

      final subscription = repository.authStateChanges().listen(events.add);
      addTearDown(subscription.cancel);

      await Future<void>.delayed(Duration.zero);

      final user = await repository.signIn(
        email: DemoCredentials.email,
        password: DemoCredentials.password,
      );

      repository.expireSession();

      await Future<void>.delayed(Duration.zero);

      expect(events, [null, user, null]);
      expect(repository.currentUser, isNull);
    });
  });
}
