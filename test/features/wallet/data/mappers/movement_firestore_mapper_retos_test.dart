import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_firestore_mapper.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

void main() {
  group('MovementFirestoreMapper — campos de auditoría (Reto 3)', () {
    final created = DateTime(2026, 11, 10, 8, 30);
    final updated = DateTime(2026, 11, 12, 18, 45);
    final deleted = DateTime(2026, 11, 20, 9);

    final audited = Movement(
      id: 'tx-100',
      title: 'Taller',
      category: 'Educación',
      amount: 80,
      type: MovementType.expense,
      date: DateTime(2026, 11, 9),
      createdAt: created,
      updatedAt: updated,
      createdBy: 'uid-ana',
      deletedAt: deleted,
    );

    test('toMap escribe los campos nuevos como Timestamp y uid', () {
      final data = MovementFirestoreMapper.toMap(audited);

      expect(data['createdAt'], isA<Timestamp>());
      expect(data['updatedAt'], isA<Timestamp>());
      expect(data['deletedAt'], isA<Timestamp>());
      expect(data['createdBy'], 'uid-ana');
    });

    test('toMap omite los campos de auditoría que son nulos', () {
      final plain = Movement(
        id: 'tx-101',
        title: 'Café',
        category: 'Alimentación',
        amount: 5,
        type: MovementType.expense,
        date: DateTime(2026, 11, 9),
      );

      final data = MovementFirestoreMapper.toMap(plain);

      expect(
        data.keys.toSet(),
        {'title', 'category', 'amount', 'type', 'date'},
      );
    });

    test('ida y vuelta conserva las fechas y el autor', () {
      final data = MovementFirestoreMapper.toMap(audited);
      final restored = MovementFirestoreMapper.fromMap('tx-100', data);

      expect(restored.createdAt, created);
      expect(restored.updatedAt, updated);
      expect(restored.deletedAt, deleted);
      expect(restored.createdBy, 'uid-ana');
      expect(restored, audited);
    });

    test('un documento anterior a los retos no falla', () {
      final restored = MovementFirestoreMapper.fromMap('tx-old', {
        'title': 'Viejo',
        'category': 'Otros',
        'amount': 1,
        'type': 'income',
        'date': Timestamp.fromDate(DateTime(2026, 11, 1)),
      });

      expect(restored.createdAt, isNull);
      expect(restored.updatedAt, isNull);
      expect(restored.deletedAt, isNull);
      expect(restored.createdBy, isNull);
      expect(restored.isDeleted, isFalse);
    });
  });
}
