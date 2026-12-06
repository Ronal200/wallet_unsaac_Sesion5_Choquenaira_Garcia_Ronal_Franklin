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

Future<GoRouter> _pump(WidgetTester tester) async {
  await tester.pumpWidget(
    WalletApp(
      firebaseStatus: const FirebaseStatus.notConfigured(),
      authRepository: FakeAuthRepository(
        user: _user,
        stream: Stream<AuthUser?>.value(_user),
      ),
      walletRepository: InMemoryWalletRepository(latency: Duration.zero),
    ),
  );
  await tester.pumpAndSettle();
  return GoRouter.of(tester.element(find.byType(Scaffold).first));
}

void main() {
  testWidgets('navega a ajustes y a una sección con goNamed', (tester) async {
    final router = await _pump(tester);

    router.goNamed('settings');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings_page')), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings_section_privacidad')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('settings_section_page')), findsOneWidget);
    expect(find.text('Sección: privacidad'), findsOneWidget);
  });

  testWidgets('un parámetro de sección inválido vuelve a /settings', (
    tester,
  ) async {
    final router = await _pump(tester);

    router.go('/settings/seccion-inexistente');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('settings_page')), findsOneWidget);
    expect(find.byKey(const Key('settings_section_page')), findsNothing);
  });
}
