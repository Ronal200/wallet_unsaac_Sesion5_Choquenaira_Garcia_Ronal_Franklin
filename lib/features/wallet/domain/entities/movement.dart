import 'package:equatable/equatable.dart';

/// Tipo de movimiento financiero.
enum MovementType { income, expense }

class Movement extends Equatable {
  const Movement({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.date,
    this.deletedAt, // Reto 2
    this.createdAt, // Reto 3
    this.updatedAt, // Reto 3
    this.createdBy, // Reto 3
  });

  final String id;
  final String title;
  final String category;
  final double amount;
  final MovementType type;
  final DateTime date;

  /// Reto 2: si no es nulo, el movimiento está en la papelera.
  final DateTime? deletedAt;

  /// Reto 3: fecha de creación (inmutable).
  final DateTime? createdAt;

  /// Reto 3: fecha de la última escritura.
  final DateTime? updatedAt;

  /// Reto 3: uid del autor (inmutable).
  final String? createdBy;

  bool get isIncome => type == MovementType.income;

  bool get isDeleted => deletedAt != null;

  double get signedAmount => isIncome ? amount : -amount;

  /// Devuelve una copia con los campos indicados.
  ///
  /// No recibe `id`: el identificador es la identidad del movimiento y no
  /// puede cambiar. Si cambiara, sería otro movimiento y la eliminación o la
  /// edición posterior fallarían.
  Movement copyWith({
    String? title,
    String? category,
    double? amount,
    MovementType? type,
    DateTime? date,
    DateTime? deletedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
  }) {
    return Movement(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      date: date ?? this.date,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        category,
        amount,
        type,
        date,
        deletedAt,
        createdAt,
        updatedAt,
        createdBy,
      ];
}
