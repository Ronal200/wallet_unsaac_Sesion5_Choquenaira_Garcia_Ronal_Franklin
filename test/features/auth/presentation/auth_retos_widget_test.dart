import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';

import '../../../helpers/fake_auth_repository.dart';

const AuthUser _user = AuthUser(
  uid: 'uid-001',
  email: 'estudiante@unsaac.edu.pe',
  displayName: 'Estudiante UNSAAC',
);

Future<void> _pumpApp(
  WidgetTester tester,
  FakeAuthRepository repository,
) async {
  // Pantalla alta para que los botones queden dentro del área visible.
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(800, 1600);

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({});

  final preferences = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    WalletApp(
      initialThemeMode: ThemeMode.light,
      themePreferences: ThemePreferences(preferences),
      firebaseStatus: const FirebaseStatus.notConfigured(),
      authRepository: repository,
    ),
  );
}

Future<void> _openAccountMenu(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Opciones de cuenta y movimientos'));
  await tester.pumpAndSettle();
}

void main() {
  group('Reto 1 - recuperación de contraseña (widget)', () {
    testWidgets(
      'muestra el mensaje genérico y envía el correo',
      (tester) async {
        final repository = FakeAuthRepository(
          stream: Stream<AuthUser?>.value(null),
        );

        await _pumpApp(tester, repository);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.byKey(const Key('login_forgot')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('login_forgot')));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('forgot_email')),
          'nadie@unsaac.edu.pe',
        );
        await tester.tap(find.byKey(const Key('forgot_submit')));
        await tester.pumpAndSettle();

        expect(find.text(AuthMessages.passwordResetSent), findsOneWidget);
        expect(repository.resetEmails, ['nadie@unsaac.edu.pe']);
      },
    );

    testWidgets(
      'un correo inválido no se envía',
      (tester) async {
        final repository = FakeAuthRepository(
          stream: Stream<AuthUser?>.value(null),
        );

        await _pumpApp(tester, repository);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.byKey(const Key('login_forgot')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('login_forgot')));
        await tester.pumpAndSettle();

        await tester.enterText(find.byKey(const Key('forgot_email')), 'abc');
        await tester.tap(find.byKey(const Key('forgot_submit')));
        await tester.pumpAndSettle();

        expect(find.text('Ingresa un correo válido.'), findsOneWidget);
        expect(repository.resetEmails, isEmpty);
      },
    );
  });

  group('Reto 2 - nombre para mostrar (widget)', () {
    testWidgets(
      'la barra muestra la inicial y el nombre, y se actualiza al editar',
      (tester) async {
        final repository = FakeAuthRepository(
          user: _user,
          stream: Stream<AuthUser?>.value(_user),
        );

        await _pumpApp(tester, repository);
        await tester.pumpAndSettle();

        final avatar = find.byKey(const Key('account_avatar'));

        expect(avatar, findsOneWidget);
        expect(
          find.descendant(of: avatar, matching: find.text('E')),
          findsOneWidget,
        );
        expect(find.text('Estudiante UNSAAC'), findsWidgets);

        await _openAccountMenu(tester);
        await tester.tap(find.text('Editar perfil'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('profile_name')),
          'Rosa Quispe',
        );
        await tester.tap(find.byKey(const Key('profile_save')));
        await tester.pumpAndSettle();

        expect(find.text('Rosa Quispe'), findsWidgets);
        expect(
          find.descendant(of: avatar, matching: find.text('R')),
          findsOneWidget,
        );
      },
    );
  });

  group('Reto 3 - sesión expirada (widget)', () {
    testWidgets(
      'una expiración muestra el aviso con la acción de volver a entrar',
      (tester) async {
        final controller = StreamController<AuthUser?>();
        addTearDown(controller.close);

        final repository = FakeAuthRepository(
          user: _user,
          stream: controller.stream,
        );

        await _pumpApp(tester, repository);

        controller.add(_user);
        await tester.pumpAndSettle();

        expect(find.text('Saldo disponible'), findsOneWidget);

        // El servidor invalida la sesión: el stream emite null.
        controller.add(null);
        await tester.pumpAndSettle();

        expect(find.text('Inicia sesión'), findsOneWidget);
        expect(find.text(AuthMessages.sessionExpired), findsOneWidget);
        expect(find.text('Volver a iniciar sesión'), findsOneWidget);

        await tester.tap(find.text('Volver a iniciar sesión'));
        await tester.pumpAndSettle();

        expect(find.text(AuthMessages.sessionExpired), findsNothing);
        expect(find.text('Inicia sesión'), findsOneWidget);
      },
    );

    testWidgets(
      'un cierre voluntario no muestra el aviso de expiración',
      (tester) async {
        final controller = StreamController<AuthUser?>();
        addTearDown(controller.close);

        final repository = FakeAuthRepository(
          user: _user,
          stream: controller.stream,
          onSignOut: () => controller.add(null),
        );

        await _pumpApp(tester, repository);

        controller.add(_user);
        await tester.pumpAndSettle();

        await _openAccountMenu(tester);
        await tester.tap(find.text('Cerrar sesión'));
        await tester.pumpAndSettle();

        await tester.tap(
          find.widgetWithText(FilledButton, 'Cerrar sesión'),
        );
        await tester.pumpAndSettle();

        expect(find.text('Inicia sesión'), findsOneWidget);
        expect(find.text(AuthMessages.sessionExpired), findsNothing);
        expect(find.text('Volver a iniciar sesión'), findsNothing);
      },
    );
  });
}
