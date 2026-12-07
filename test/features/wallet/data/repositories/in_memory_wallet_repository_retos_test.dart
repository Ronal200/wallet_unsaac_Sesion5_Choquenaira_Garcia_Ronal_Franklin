import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/rules/month_range.dart';

Movement _movement(String id, DateTime date, {double amount = 10}) {
  return Movement(
    id: id,
    title: 'Mov $id',
    category: 'Test',
    amount: amount,
    type: MovementType.expense,
    date: date,
  );
}

void main() {
  late InMemoryWalletRepository repository;

  setUp(() {
    repository = InMemoryWalletRepository(latency: Duration.zero);
  });

  group('MonthRange', () {
    test('cubre desde el día 1 hasta antes del mes siguiente', () {
      final range = MonthRange(DateTime(2026, 11, 15));

      expect(range.start, DateTime(2026, 11));
      expect(range.end, DateTime(2026, 12));
      expect(range.contains(DateTime(2026, 11)), isTrue);
      expect(range.contains(DateTime(2026, 11, 30, 23, 59)), isTrue);
      expect(range.contains(DateTime(2026, 12)), isFalse);
      expect(range.contains(DateTime(2026, 10, 31)), isFalse);
    });

    test('diciembre termina en enero del año siguiente', () {
      final range = MonthRange(DateTime(2026, 12, 20));

      expect(range.end, DateTime(2027));
    });
  });

  group('Reto 1: watchMonth', () {
    test('no trae documentos de otro mes', () async {
      await repository.addMovement(_movement('tx-oct', DateTime(2026, 10, 28)));

      final november = await repository.watchMonth(DateTime(2026, 11)).first;
      final october = await repository.watchMonth(DateTime(2026, 10)).first;

      expect(november.movements, hasLength(7));
      expect(november.movements.any((m) => m.id == 'tx-oct'), isFalse);
      expect(october.movements.map((m) => m.id), ['tx-oct']);
    });

    test('ordena por fecha descendente', () async {
      final november = await repository.watchMonth(DateTime(2026, 11)).first;
      final dates = november.movements.map((m) => m.date).toList();

      for (var i = 0; i < dates.length - 1; i++) {
        expect(dates[i].isBefore(dates[i + 1]), isFalse);
      }
      expect(november.movements.first.id, 'tx-007');
    });

    test('respeta el límite del mes', () async {
      await repository.addMovement(
        _movement('tx-ultimo', DateTime(2026, 11, 30, 23, 59)),
      );
      await repository.addMovement(_movement('tx-dic', DateTime(2026, 12)));

      final november = await repository.watchMonth(DateTime(2026, 11)).first;
      final december = await repository.watchMonth(DateTime(2026, 12)).first;

      expect(november.movements.any((m) => m.id == 'tx-ultimo'), isTrue);
      expect(november.movements.any((m) => m.id == 'tx-dic'), isFalse);
      expect(december.movements.map((m) => m.id), ['tx-dic']);
    });

    test('emite de nuevo cuando cambia el mes observado', () async {
      final events = <WalletSummary>[];
      final subscription =
          repository.watchMonth(DateTime(2026, 11)).listen(events.add);

      await Future<void>.delayed(Duration.zero);
      await repository.addMovement(_movement('tx-nov', DateTime(2026, 11, 20)));
      await repository.addMovement(_movement('tx-oct', DateTime(2026, 10, 20)));
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(events.first.movements, hasLength(7));
      expect(events[1].movements, hasLength(8));
      expect(events.last.movements.any((m) => m.id == 'tx-oct'), isFalse);
    });
  });

  group('Reto 2: softDelete', () {
    test('el movimiento desaparece de la lista pero no se borra', () async {
      final summary = await repository.softDelete('tx-001');

      expect(summary.movements, hasLength(6));
      expect(summary.movements.any((m) => m.id == 'tx-001'), isFalse);
      expect(summary.income, 570);

      final loaded = await repository.loadSummary();
      expect(loaded.movements.any((m) => m.id == 'tx-001'), isFalse);
    });

    test('la papelera se reconstruye y el id se conserva', () async {
      await repository.softDelete('tx-001');

      expect(repository.trash, hasLength(1));
      expect(repository.trash.single.id, 'tx-001');
      expect(repository.trash.single.title, 'Sueldo de prácticas');
      expect(repository.trash.single.deletedAt, isNotNull);
      expect(repository.trash.single.isDeleted, isTrue);
    });

    test('es idempotente y no falla con un id inexistente', () async {
      await repository.softDelete('tx-001');
      await repository.softDelete('tx-001');
      final summary = await repository.softDelete('no-existe');

      expect(summary.movements, hasLength(6));
      expect(repository.trash, hasLength(1));
    });

    test('watchSummary emite sin el movimiento borrado', () async {
      final events = <WalletSummary>[];
      final subscription = repository.watchSummary().listen(events.add);

      await Future<void>.delayed(Duration.zero);
      await repository.softDelete('tx-002');
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(events, hasLength(2));
      expect(events.first.movements, hasLength(7));
      expect(events.last.movements, hasLength(6));
    });

    test('watchMonth también oculta la papelera', () async {
      await repository.softDelete('tx-001');

      final november = await repository.watchMonth(DateTime(2026, 11)).first;

      expect(november.movements, hasLength(6));
    });
  });
}
