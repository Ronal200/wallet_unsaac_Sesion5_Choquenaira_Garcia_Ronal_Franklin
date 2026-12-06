import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';

import 'helpers/fake_auth_repository.dart';

const AuthUser _user = AuthUser(
  uid: 'uid-001',
  email: 'estudiante@unsaac.edu.pe',
  displayName: 'Estudiante UNSAAC',
);

void main() {
  testWidgets(
    'si el stream emite null en /profile, redirige y avisa expiración',
    (tester) async {
      final controller = StreamController<AuthUser?>();
      addTearDown(controller.close);

      await tester.pumpWidget(
        WalletApp(
          firebaseStatus: const FirebaseStatus.notConfigured(),
          authRepository: FakeAuthRepository(
            user: _user,
            stream: controller.stream,
          ),
          walletRepository: InMemoryWalletRepository(latency: Duration.zero),
        ),
      );
      controller.add(_user);
      await tester.pumpAndSettle();

      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/profile');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('profile_logout')), findsOneWidget);

      controller.add(null); // expiración: no hubo cierre voluntario
      await tester.pumpAndSettle();

      expect(find.text('Inicia sesión'), findsOneWidget);
      expect(find.byKey(const Key('snack_session_expired')), findsOneWidget);
    },
  );

  testWidgets('el cierre voluntario NO se muestra como expiración', (
    tester,
  ) async {
    final controller = StreamController<AuthUser?>();
    addTearDown(controller.close);

    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: const FirebaseStatus.notConfigured(),
        authRepository: FakeAuthRepository(
          user: _user,
          stream: controller.stream,
          onSignOut: () => controller.add(null),
        ),
        walletRepository: InMemoryWalletRepository(latency: Duration.zero),
      ),
    );
    controller.add(_user);
    await tester.pumpAndSettle();

    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/profile');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_logout')));
    await tester.pumpAndSettle();

    expect(find.text('Inicia sesión'), findsOneWidget);
    expect(find.byKey(const Key('snack_session_expired')), findsNothing);
  });
}
