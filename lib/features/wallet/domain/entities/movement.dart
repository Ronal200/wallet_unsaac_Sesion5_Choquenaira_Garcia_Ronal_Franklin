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
  });

  final String id;
  final String title;
  final String category;
  final double amount;
  final MovementType type;
  final DateTime date;

  bool get isIncome => type == MovementType.income;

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
  }) {
    return Movement(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      date: date ?? this.date,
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
      ];
}
