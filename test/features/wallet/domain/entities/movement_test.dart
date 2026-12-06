import 'package:flutter_test/flutter_test.dart';

import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

void main() {
  group('Movement.copyWith', () {
    final original = Movement(
      id: 'tx-001',
      title: 'Sueldo de prácticas',
      category: 'Trabajo',
      amount: 1200,
      type: MovementType.income,
      date: DateTime(2026, 11, 2),
    );

    test('conserva el id y cambia solo los campos indicados', () {
      final copy = original.copyWith(title: 'Sueldo', amount: 900);

      expect(copy.id, original.id);
      expect(copy.title, 'Sueldo');
      expect(copy.amount, 900);
      expect(copy.category, original.category);
      expect(copy.type, original.type);
      expect(copy.date, original.date);
    });

    test('sin argumentos devuelve un movimiento igual por valor', () {
      expect(original.copyWith(), equals(original));
    });
  });
}
