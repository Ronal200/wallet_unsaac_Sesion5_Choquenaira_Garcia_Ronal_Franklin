import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';

import 'package:wallet_unsaac/core/config/demo_credentials.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';

/// Repositorio falso: toda operación falla, sin red ni Firebase.
class _AlwaysFailingRepository implements WalletRepository {
  @override
  Future<WalletSummary> loadSummary() async =>
      throw Exception('Servicio no disponible');
  
  @override
  Stream<WalletSummary> watchSummary() =>
      Stream<WalletSummary>.error(Exception('Servicio no disponible'));

  @override
  Stream<WalletSummary> watchMonth(DateTime month) =>
      Stream<WalletSummary>.error(Exception('Servicio no disponible'));

  @override
  Future<WalletSummary> softDelete(String movementId) async =>
      throw Exception('Servicio no disponible');

  @override
  Future<WalletSummary> addMovement(Movement movement) async =>
      throw Exception('Servicio no disponible');

  @override
  Future<WalletSummary> removeMovement(String movementId) async =>
      throw Exception('Servicio no disponible');

  @override
  Future<WalletSummary> clearMovements() async =>
      throw Exception('Servicio no disponible');

  @override
  Future<WalletSummary> updateMovement(Movement movement) async =>
      throw Exception('Servicio no disponible');
}

/// Carga bien pero falla al agregar; cuenta las lecturas para verificar
/// que «Reintentar» envía MovementsStarted.
class _AddFailsRepository extends InMemoryWalletRepository {
  _AddFailsRepository() : super(latency: Duration.zero);

  int loadCalls = 0;

  @override
  Future<WalletSummary> loadSummary() {
    loadCalls++;
    return super.loadSummary();
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async =>
      throw Exception('Servicio no disponible');
}


Future<void> _pumpApp(
  WidgetTester tester,
  WalletRepository repository,
) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(800, 1600);

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({});

  final preferences =
      ThemePreferences(await SharedPreferences.getInstance());

  // Crear una sesión autenticada para las pruebas.
  final authRepository = InMemoryAuthRepository(
    latency: Duration.zero,
  );

  await authRepository.signIn(
    email: DemoCredentials.email,
    password: DemoCredentials.password,
  );

  await tester.pumpWidget(
    WalletApp(
      initialThemeMode: ThemeMode.light,
      themePreferences: preferences,
      firebaseStatus: const FirebaseStatus.notConfigured(),
      repository: repository,
      authRepository: authRepository,
    ),
  );

  await tester.pumpAndSettle();
}


Finder _inSnackBar(String text) => find.descendant(
      of: find.byType(SnackBar),
      matching: find.text(text),
    );

void main() {
  testWidgets(
    'R3: un fallo de carga muestra el SnackBar una sola vez y la vista de error',
    (tester) async {
      await _pumpApp(tester, _AlwaysFailingRepository());

      expect(find.byType(SnackBar), findsOneWidget);
      expect(_inSnackBar(MovementsBloc.loadFailureMessage), findsOneWidget);

      // La vista de error completa se conserva para la carga inicial.
      expect(
        find.text('Revisa la conexión y vuelve a intentarlo.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'R3: un fallo de alta muestra el SnackBar y la lista no se pierde',
    (tester) async {
      await _pumpApp(tester, _AddFailsRepository());

      await tester.tap(find.text('Ingreso'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(_inSnackBar(MovementsBloc.addFailureMessage), findsOneWidget);

      // Sin vista de error completa y con la lista todavía visible.
      expect(
        find.text('Revisa la conexión y vuelve a intentarlo.'),
        findsNothing,
      );
      expect(find.text('Sueldo de prácticas'), findsOneWidget);
    },
  );

  testWidgets(
    'R3: «Reintentar» envía MovementsStarted y vuelve a leer el resumen',
    (tester) async {
      final repository = _AddFailsRepository();
      await _pumpApp(tester, repository);

      await tester.tap(find.text('Ingreso'));
      await tester.pumpAndSettle();

      final callsBeforeRetry = repository.loadCalls;

      await tester.tap(_inSnackBar('Reintentar'));
      await tester.pumpAndSettle();

      expect(repository.loadCalls, callsBeforeRetry + 1);
      expect(find.text('Sueldo de prácticas'), findsOneWidget);
    },
  );
}
