import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Traduce entre la entidad de dominio y el documento de Firestore.
abstract final class MovementFirestoreMapper {
  static Map<String, Object?> toMap(Movement movement) {
    return {
      'title': movement.title,
      'category': movement.category,
      'amount': movement.amount,
      'type': movement.type.name,
      'date': Timestamp.fromDate(movement.date),
    };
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
}
