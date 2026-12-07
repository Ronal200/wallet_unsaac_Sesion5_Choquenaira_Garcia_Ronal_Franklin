import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Traduce entre la entidad de dominio y el documento de Firestore.
abstract final class MovementFirestoreMapper {
  /// Los campos opcionales (Reto 2 y 3) solo se escriben si tienen valor.
  static Map<String, Object?> toMap(Movement movement) {
    return {
      'title': movement.title,
      'category': movement.category,
      'amount': movement.amount,
      'type': movement.type.name,
      'date': Timestamp.fromDate(movement.date),
      'deletedAt': ?_optionalTimestamp(movement.deletedAt), // Reto 2
      'createdAt': ?_optionalTimestamp(movement.createdAt), // Reto 3
      'updatedAt': ?_optionalTimestamp(movement.updatedAt), // Reto 3
      'createdBy': ?movement.createdBy, // Reto 3
    };
  }
  static Timestamp? _optionalTimestamp(DateTime? value) {
    return value == null ? null : Timestamp.fromDate(value);
  }

  static Movement fromMap(String id, Map<String, dynamic> data) {
    final rawDate = data['date'];
    final DateTime date;
    if (rawDate is Timestamp) {
      date = rawDate.toDate();
    } else if (rawDate is String) {
      date = DateTime.parse(rawDate);
    } else {
      date = DateTime.fromMillisecondsSinceEpoch(0);
    }

    final rawAuthor = data['createdBy'];

    return Movement(
      id: id,
      title: (data['title'] as String?)?.trim().isNotEmpty == true
          ? (data['title'] as String).trim()
          : 'Sin título',
      category: (data['category'] as String?) ?? 'Sin categoría',
      amount: (data['amount'] as num?)?.toDouble() ?? 0,
      type: data['type'] == MovementType.income.name
          ? MovementType.income
          : MovementType.expense,
      date: date,
      deletedAt: _optionalDate(data['deletedAt']), // Reto 2
      createdAt: _optionalDate(data['createdAt']), // Reto 3
      updatedAt: _optionalDate(data['updatedAt']), // Reto 3
      createdBy: rawAuthor is String ? rawAuthor : null, // Reto 3
    );
  }

  static Movement fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    if (data == null) {
      throw StateError('El documento ${snapshot.id} no tiene datos.');
    }
    return fromMap(snapshot.id, data);
  }

  static DateTime? _optionalDate(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }
}
