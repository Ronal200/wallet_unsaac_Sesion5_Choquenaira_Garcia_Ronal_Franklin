import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';

import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Semilla determinista: dos movimientos con fechas fijas.

final Movement _income = Movement(
  id: 'tx-001',
  title: 'Sueldo de prácticas',
  category: 'Trabajo',
  amount: 1200.00,
  type: MovementType.income,
  date: DateTime(2026, 11, 2),
);

final Movement _expense = Movement(
  id: 'tx-002',
  title: 'Pasajes al campus',
  category: 'Transporte',
  amount: 48.00,
  type: MovementType.expense,
  date: DateTime(2026, 11, 6),
);

final List<Movement> _seed = [
  _income,
  _expense,
];

/// Movimiento utilizado para probar el alta.

final Movement _newMovement = Movement(
  id: 'tx-003',
  title: 'Almuerzo en el comedor',
  category: 'Alimentación',
  amount: 7.50,
  type: MovementType.expense,
  date: DateTime(2026, 11, 7),
);

/// Construye un MovementsBloc con repositorio en memoria.

MovementsBloc _buildBloc() {
  return MovementsBloc(
    repository: InMemoryWalletRepository(
      latency: Duration.zero,
      movements: _seed,
    ),
  );
}

void main() {
  group('MovementsBloc', () {
    // 1. Estado inicial.

    blocTest<MovementsBloc, MovementsState>(
      'inicia en MovementsInitial',
      build: _buildBloc,
      verify: (bloc) {
        expect(
          bloc.state,
          isA<MovementsInitial>(),
        );
      },
    );

    // 2. Carga inicial.

    blocTest<MovementsBloc, MovementsState>(
      'emite [cargando, listo] al iniciar',
      build: _buildBloc,
      act: (bloc) => bloc.add(const MovementsStarted()),
      expect: () => [
        const MovementsLoading(),
        MovementsReady(
          WalletSummary(movements: _seed),
        ),
      ],
    );

    // 3. Agregar movimiento.

    blocTest<MovementsBloc, MovementsState>(
      'emite el resumen con el movimiento nuevo al agregar',
      build: _buildBloc,
      act: (bloc) => bloc.add(
        MovementAdded(_newMovement),
      ),
      expect: () => [
        MovementsReady(
          WalletSummary(
            movements: [..._seed, _newMovement],
          ),
        ),
      ],
    );

    // 4. Eliminar movimiento.

    blocTest<MovementsBloc, MovementsState>(
      'emite el resumen sin el movimiento al eliminar',
      build: _buildBloc,
      act: (bloc) => bloc.add(
        const MovementRemoved('tx-001'),
      ),
      expect: () => [
        MovementsReady(
          WalletSummary(
            movements: [_expense],
          ),
        ),
      ],
    );

    // 5. Eliminar un movimiento inexistente.

    blocTest<MovementsBloc, MovementsState>(
      'no emite si el resumen no cambia',
      build: _buildBloc,
      seed: () => MovementsReady(
        WalletSummary(movements: _seed),
      ),
      act: (bloc) => bloc.add(
        const MovementRemoved('tx-inexistente'),
      ),
      expect: () => <MovementsState>[],
    );

    // 6. Vaciar historial.

    blocTest<MovementsBloc, MovementsState>(
      'vacía el historial con MovementsCleared',
      build: _buildBloc,
      act: (bloc) => bloc.add(
        const MovementsCleared(),
      ),
      expect: () => [
        const MovementsReady(
          WalletSummary(movements: []),
        ),
      ],
    );

    // 7. Error durante la lectura.

    blocTest<MovementsBloc, MovementsState>(
      'emite carga y error cuando falla la lectura',
      build: () => MovementsBloc(
        repository: _FailingRepository(),
      ),
      act: (bloc) => bloc.add(
        const MovementsStarted(),
      ),
      expect: () => [
        const MovementsLoading(),
        const MovementsFailure(
          MovementsBloc.loadFailureMessage,
        ),
      ],
    );

    // 8. Error al agregar.

    blocTest<MovementsBloc, MovementsState>(
      'emite error cuando falla el alta',
      build: () => MovementsBloc(
        repository: _FailingRepository(),
      ),
      act: (bloc) => bloc.add(
        MovementAdded(_newMovement),
      ),
      expect: () => [
        const MovementsFailure(
          MovementsBloc.addFailureMessage,
        ),
      ],
    );

    // 9. Error al eliminar.

    blocTest<MovementsBloc, MovementsState>(
      'emite error cuando falla la eliminación',
      build: () => MovementsBloc(
        repository: _FailingRepository(),
      ),
      act: (bloc) => bloc.add(
        const MovementRemoved('tx-001'),
      ),
      expect: () => [
        const MovementsFailure(
          MovementsBloc.removeFailureMessage,
        ),
      ],
    );

    // 10. Error al vaciar historial.

    blocTest<MovementsBloc, MovementsState>(
      'emite error cuando falla la limpieza',
      build: () => MovementsBloc(
        repository: _FailingRepository(),
      ),
      act: (bloc) => bloc.add(
        const MovementsCleared(),
      ),
      expect: () => [
        const MovementsFailure(
          MovementsBloc.clearFailureMessage,
        ),
      ],
    );

    // ---------------------------------------------------------------
    // RETO 1 — Edición de un movimiento.
    // ---------------------------------------------------------------

    blocTest<MovementsBloc, MovementsState>(
      'R1: edita el movimiento conservando id y posición, y recalcula el saldo',
      build: _buildBloc,
      act: (bloc) => bloc.add(
        MovementUpdated(_income.copyWith(amount: 1000.00)),
      ),
      expect: () => [
        MovementsReady(
          WalletSummary(
            movements: [
              _income.copyWith(amount: 1000.00),
              _expense,
            ],
          ),
        ),
      ],
      verify: (bloc) {
        final ready = bloc.state as MovementsReady;

        expect(ready.summary.movements.length, 2);
        expect(ready.summary.movements.first.id, 'tx-001');
        expect(ready.summary.balance, 952.00);
      },
    );

    blocTest<MovementsBloc, MovementsState>(
      'R1: no duplica ni emite si el id editado no existe',
      build: _buildBloc,
      seed: () => MovementsReady(
        WalletSummary(movements: _seed),
      ),
      act: (bloc) => bloc.add(
        MovementUpdated(_newMovement),
      ),
      expect: () => <MovementsState>[],
    );

    blocTest<MovementsBloc, MovementsState>(
      'R1: emite error cuando falla la edición',
      build: () => MovementsBloc(
        repository: _FailingRepository(),
      ),
      act: (bloc) => bloc.add(
        MovementUpdated(_income.copyWith(amount: 1.00)),
      ),
      expect: () => [
        const MovementsFailure(
          MovementsBloc.updateFailureMessage,
        ),
      ],
    );

    // ---------------------------------------------------------------
    // RETO 2 — Guardado visible con isSaving.
    // ---------------------------------------------------------------

    blocTest<MovementsBloc, MovementsState>(
      'R2: emite [guardando, listo] al agregar desde Ready',
      build: _buildBloc,
      seed: () => MovementsReady(
        WalletSummary(movements: _seed),
      ),
      act: (bloc) => bloc.add(
        MovementAdded(_newMovement),
      ),
      expect: () => [
        MovementsReady(
          WalletSummary(movements: _seed),
          isSaving: true,
        ),
        MovementsReady(
          WalletSummary(movements: [..._seed, _newMovement]),
          isSaving: false,
        ),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'R2: no repite la emisión si ya estaba guardando',
      build: _buildBloc,
      seed: () => MovementsReady(
        WalletSummary(movements: _seed),
        isSaving: true,
      ),
      act: (bloc) => bloc.add(
        MovementAdded(_newMovement),
      ),
      expect: () => [
        MovementsReady(
          WalletSummary(movements: [..._seed, _newMovement]),
        ),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'R2: si el alta falla, conserva la lista en el error (isSaving: false)',
      build: () => MovementsBloc(
        repository: _FailingRepository(),
      ),
      seed: () => MovementsReady(
        WalletSummary(movements: _seed),
      ),
      act: (bloc) => bloc.add(
        MovementAdded(_newMovement),
      ),
      expect: () => [
        MovementsReady(
          WalletSummary(movements: _seed),
          isSaving: true,
        ),
        MovementsFailure(
          MovementsBloc.addFailureMessage,
          lastReady: MovementsReady(
            WalletSummary(movements: _seed),
          ),
        ),
      ],
    );

    // ---------------------------------------------------------------
    // RETO 3 — Error visible: el fallo de baja conserva la lista.
    // ---------------------------------------------------------------

    blocTest<MovementsBloc, MovementsState>(
      'R3: si la baja falla, el error conserva el último resumen',
      build: () => MovementsBloc(
        repository: _FailingRepository(),
      ),
      seed: () => MovementsReady(
        WalletSummary(movements: _seed),
      ),
      act: (bloc) => bloc.add(
        const MovementRemoved('tx-001'),
      ),
      expect: () => [
        MovementsFailure(
          MovementsBloc.removeFailureMessage,
          lastReady: MovementsReady(
            WalletSummary(movements: _seed),
          ),
        ),
      ],
    );

    // ---------------------------------------------------------------
    // RETO 4 — Filtro por tipo.
    // ---------------------------------------------------------------

    blocTest<MovementsBloc, MovementsState>(
      'R4: filtro de ingresos muestra solo ingresos y no cambia el saldo',
      build: _buildBloc,
      seed: () => MovementsReady(
        WalletSummary(movements: _seed),
      ),
      act: (bloc) => bloc.add(
        const MovementsFilterChanged(MovementFilter.income),
      ),
      expect: () => [
        MovementsReady(
          WalletSummary(movements: _seed),
          filter: MovementFilter.income,
        ),
      ],
      verify: (bloc) {
        final ready = bloc.state as MovementsReady;

        expect(ready.visibleMovements, [_income]);
        expect(ready.summary.balance, 1152.00);
      },
    );

    blocTest<MovementsBloc, MovementsState>(
      'R4: filtro de egresos muestra solo egresos y no cambia el saldo',
      build: _buildBloc,
      seed: () => MovementsReady(
        WalletSummary(movements: _seed),
      ),
      act: (bloc) => bloc.add(
        const MovementsFilterChanged(MovementFilter.expense),
      ),
      expect: () => [
        MovementsReady(
          WalletSummary(movements: _seed),
          filter: MovementFilter.expense,
        ),
      ],
      verify: (bloc) {
        final ready = bloc.state as MovementsReady;

        expect(ready.visibleMovements, [_expense]);
        expect(ready.summary.balance, 1152.00);
      },
    );

    blocTest<MovementsBloc, MovementsState>(
      'R4: filtro «todos» vuelve a mostrar todos y no cambia el saldo',
      build: _buildBloc,
      seed: () => MovementsReady(
        WalletSummary(movements: _seed),
        filter: MovementFilter.income,
      ),
      act: (bloc) => bloc.add(
        const MovementsFilterChanged(MovementFilter.all),
      ),
      expect: () => [
        MovementsReady(
          WalletSummary(movements: _seed),
          filter: MovementFilter.all,
        ),
      ],
      verify: (bloc) {
        final ready = bloc.state as MovementsReady;

        expect(ready.visibleMovements, _seed);
        expect(ready.summary.balance, 1152.00);
      },
    );

    blocTest<MovementsBloc, MovementsState>(
      'R4: el filtro se conserva al agregar un movimiento',
      build: _buildBloc,
      seed: () => MovementsReady(
        WalletSummary(movements: _seed),
        filter: MovementFilter.expense,
      ),
      act: (bloc) => bloc.add(
        MovementAdded(_newMovement),
      ),
      expect: () => [
        MovementsReady(
          WalletSummary(movements: _seed),
          isSaving: true,
          filter: MovementFilter.expense,
        ),
        MovementsReady(
          WalletSummary(movements: [..._seed, _newMovement]),
          filter: MovementFilter.expense,
        ),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'R4: ignora el cambio de filtro si todavía no hay resumen',
      build: _buildBloc,
      act: (bloc) => bloc.add(
        const MovementsFilterChanged(MovementFilter.income),
      ),
      expect: () => <MovementsState>[],
    );
  });
}

/// Repositorio falso que falla en todas las operaciones.
/// Permite probar los errores sin Firebase ni conexión a internet.

class _FailingRepository implements WalletRepository {
  @override
  Future<WalletSummary> loadSummary() async {
    throw Exception('Servicio no disponible');
  }
  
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
  Future<WalletSummary> addMovement(Movement movement) async {
    throw Exception('Servicio no disponible');
  }

  @override
  Future<WalletSummary> removeMovement(String movementId) async {
    throw Exception('Servicio no disponible');
  }

  @override
  Future<WalletSummary> clearMovements() async {
    throw Exception('Servicio no disponible');
  }

  @override
  Future<WalletSummary> updateMovement(Movement movement) async {
    throw Exception('Servicio no disponible');
  }
}
