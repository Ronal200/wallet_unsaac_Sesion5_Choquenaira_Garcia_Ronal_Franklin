
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/core/utils/money.dart';

import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';

import 'package:wallet_unsaac/features/wallet/presentation/cubits/balance_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/balance_state.dart';

import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'muestra el saldo y los movimientos cuando BalanceCubit tiene éxito',
    (WidgetTester tester) async {
      // Pantalla alta: con el filtro del Reto 4 la lista queda más abajo
      // y los finders ignoran lo que está fuera del área visible.
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(800, 1600);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. Simular SharedPreferences en memoria.
      SharedPreferences.setMockInitialValues({});

      final preferences = await SharedPreferences.getInstance();

      // 2. Crear el repositorio en memoria.
      final repository = InMemoryWalletRepository(
        latency: Duration.zero,
      );

      // 3. Crear el BalanceCubit real.
      final balanceCubit = BalanceCubit(repository);

      // 4. Crear el MovementsBloc real.
      final movementsBloc = MovementsBloc(
        repository: repository,
      );

      // 5. Crear el ThemeCubit real.
      final themeCubit = ThemeCubit(
        initialMode: ThemeMode.light,
        preferences: ThemePreferences(preferences),
      );

      // 6. Cargar el resumen de la billetera.
      await balanceCubit.load();

      // 7. Cargar los movimientos.
      movementsBloc.add(const MovementsStarted());

      await movementsBloc.stream.firstWhere(
        (state) => state is! MovementsLoading,
      );

      // 8. Obtener el resumen exitoso.
      final successState = balanceCubit.state as BalanceSuccess;
      final summary = successState.summary;

      // 9. Liberar los Cubits y Bloc al terminar la prueba.
      addTearDown(() async {
        await balanceCubit.close();
        await movementsBloc.close();
        await themeCubit.close();
      });

      // 10. Construir la pantalla.
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<BalanceCubit>.value(
              value: balanceCubit,
            ),
            BlocProvider<MovementsBloc>.value(
              value: movementsBloc,
            ),
            BlocProvider<ThemeCubit>.value(
              value: themeCubit,
            ),
          ],
          child: MaterialApp(
            home: WalletHomePage(
              firebaseStatus: const FirebaseStatus.notConfigured(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // 11. COMPROBAR EL SALDO.
      expect(
        find.text('Saldo disponible'),
        findsOneWidget,
      );

      expect(
        find.text(MoneyFormat.soles(summary.balance)),
        findsOneWidget,
      );

      // 12. COMPROBAR EL TÍTULO DE MOVIMIENTOS.
      expect(
        find.text('Últimos movimientos'),
        findsOneWidget,
      );

      // 13. COMPROBAR EL PRIMER MOVIMIENTO.
      expect(
        find.text('Sueldo de prácticas'),
        findsOneWidget,
      );

      // 14. DESPLAZARSE HASTA EL SIGUIENTE MOVIMIENTO.
      await tester.scrollUntilVisible(
        find.text('Beca de comedor'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.pumpAndSettle();

      // 15. COMPROBAR EL SEGUNDO MOVIMIENTO.
      expect(
        find.text('Beca de comedor'),
        findsOneWidget,
      );
    },
  );
}
