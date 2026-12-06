import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter_test/flutter_test.dart';

import 'package:wallet_unsaac/features/auth/data/mappers/firebase_auth_error_mapper.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';

AuthException _map(String code) =>
    mapFirebaseAuthException(FirebaseAuthException(code: code));

void main() {
  group('mapFirebaseAuthException', () {
    test('operation-not-allowed informa que el proveedor no está habilitado',
        () {
      final error = _map('operation-not-allowed');

      expect(error.reason, AuthFailureReason.operationNotAllowed);
      expect(error.message, AuthMessages.operationNotAllowed);
    });

    test('user-not-found y wrong-password dan el mismo mensaje genérico', () {
      final notFound = _map('user-not-found');
      final wrongPassword = _map('wrong-password');

      expect(notFound.reason, AuthFailureReason.invalidCredentials);
      expect(wrongPassword.reason, AuthFailureReason.invalidCredentials);
      expect(notFound.message, wrongPassword.message);
      expect(notFound.message, AuthMessages.invalidCredentials);
    });

    test('network-request-failed informa que no hay conexión', () {
      final error = _map('network-request-failed');

      expect(error.reason, AuthFailureReason.network);
      expect(error.message, AuthMessages.network);
    });

    test('un código desconocido no expone detalles internos', () {
      final error = _map('codigo-inventado-xyz');

      expect(error.reason, AuthFailureReason.unknown);
      expect(error.message, AuthMessages.unknown);
      expect(error.message.contains('codigo-inventado-xyz'), isFalse);
    });

    test('user-token-expired se traduce a sesión expirada', () {
      final error = _map('user-token-expired');

      expect(error.reason, AuthFailureReason.sessionExpired);
      expect(error.message, AuthMessages.sessionExpired);
    });

    test('requires-recent-login se traduce a sesión expirada', () {
      expect(
        _map('requires-recent-login').reason,
        AuthFailureReason.sessionExpired,
      );
    });
  });
}
