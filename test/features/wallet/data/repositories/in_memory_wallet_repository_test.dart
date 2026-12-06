import 'package:flutter_test/flutter_test.dart';

import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

void main() {
  group('InMemoryWalletRepository', () {
    late InMemoryWalletRepository repository;

    setUp(() {
      repository = InMemoryWalletRepository(
        latency: Duration.zero,
      );
    });

    test('carga correctamente los movimientos iniciales', () async {
      final summary = await repository.loadSummary();

      expect(summary.movements, isNotEmpty);
      expect(summary.movements.length, 7);
    });

    test('calcula correctamente los ingresos', () async {
      final summary = await repository.loadSummary();

      expect(summary.income, 1770);
    });

    test('calcula correctamente los gastos', () async {
      final summary = await repository.loadSummary();

      expect(summary.expenses, closeTo(495.40, 0.001));
    });

    test('calcula correctamente el saldo', () async {
      final summary = await repository.loadSummary();

      expect(summary.balance, closeTo(1274.60, 0.001));
    });

    test('agrega un nuevo movimiento', () async {
      final movement = Movement(
        id: 'test-001',
        title: 'Ingreso de prueba',
        category: 'Trabajo',
        amount: 100,
        type: MovementType.income,
        date: DateTime(2026, 11, 28),
      );

      final summary = await repository.addMovement(movement);

      expect(summary.movements.length, 8);
      expect(summary.income, 1870);
    });

    test('elimina un movimiento existente', () async {
      final initial = await repository.loadSummary();
      final movementId = initial.movements.first.id;

      final summary = await repository.removeMovement(movementId);

      expect(summary.movements.length, 6);
      expect(
        summary.movements.any((m) => m.id == movementId),
        false,
      );
    });

    test('no falla al eliminar un ID inexistente', () async {
      final summary = await repository.removeMovement('no-existe');

      expect(summary.movements.length, 7);
    });

    test('R1: actualiza un movimiento conservando id y posición', () async {
      final initial = await repository.loadSummary();
      final original = initial.movements[1]; // Beca de comedor: 450 ingreso.
      final edited = original.copyWith(amount: 500);

      final summary = await repository.updateMovement(edited);

      expect(summary.movements.length, 7);
      expect(summary.movements[1], edited);
      expect(summary.movements[1].id, original.id);
      expect(summary.balance, closeTo(1324.60, 0.001));
    });

    test('R1: no duplica ni falla al actualizar un ID inexistente', () async {
      final ghost = Movement(
        id: 'no-existe',
        title: 'Fantasma',
        category: 'Otros',
        amount: 10,
        type: MovementType.income,
        date: DateTime(2026, 11, 28),
      );

      final summary = await repository.updateMovement(ghost);

      expect(summary.movements.length, 7);
      expect(summary.balance, closeTo(1274.60, 0.001));
    });

    test('vacía todos los movimientos', () async {
      final summary = await repository.clearMovements();

      expect(summary.movements, isEmpty);
      expect(summary.balance, 0);
      expect(summary.income, 0);
      expect(summary.expenses, 0);
    });

    test('watchSummary emite el estado inicial y los cambios', () async {
      final repository = InMemoryWalletRepository(latency: Duration.zero);
      final events = <WalletSummary>[];
      final subscription = repository.watchSummary().listen(events.add);

      await Future<void>.delayed(Duration.zero);
      await repository.addMovement(
        Movement(
          id: 'tx-test',
          title: 'Prueba',
          category: 'Test',
          amount: 10,
          type: MovementType.expense,
          date: DateTime(2026, 11, 23),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();
      await repository.dispose();

      expect(events, hasLength(2));
      expect(events.first.movements, hasLength(7));
      expect(events.last.movements, hasLength(8));
      expect(events.last.movements.any((m) => m.id == 'tx-test'), isTrue);
    });
  });
}
