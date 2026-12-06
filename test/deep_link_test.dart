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

Future<GoRouter> _pump(WidgetTester tester, AuthUser? user) async {
  await tester.pumpWidget(
    WalletApp(
      firebaseStatus: const FirebaseStatus.notConfigured(),
      authRepository: FakeAuthRepository(
        user: user,
        stream: Stream<AuthUser?>.value(user),
      ),
      walletRepository: InMemoryWalletRepository(latency: Duration.zero),
    ),
  );
  await tester.pumpAndSettle();
  return GoRouter.of(tester.element(find.byType(Scaffold).first));
}

void main() {
  testWidgets('el enlace profundo abre el detalle con sesión', (tester) async {
    final router = await _pump(tester, _user);

    router.go('/movement/tx-001');
    await tester.pumpAndSettle();

    expect(find.text('Detalle del movimiento'), findsOneWidget);
    expect(find.text('Ruta: /movement/tx-001'), findsOneWidget);
  });

  testWidgets('el enlace profundo redirige al login sin sesión', (
    tester,
  ) async {
    final router = await _pump(tester, null);

    router.go('/movement/tx-001');
    await tester.pumpAndSettle();

    expect(find.text('Inicia sesión'), findsOneWidget);
    expect(find.text('Detalle del movimiento'), findsNothing);
  });
}
