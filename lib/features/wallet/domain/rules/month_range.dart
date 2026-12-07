/// Rango semiabierto [start, end) de un mes calendario.
///
/// Reto 1: se comparte entre el repositorio en memoria y el de Firestore para
/// que ambos filtren exactamente igual.
final class MonthRange {
  MonthRange(DateTime month)
    : start = DateTime(month.year, month.month),
      end = DateTime(month.year, month.month + 1);

  final DateTime start;
  final DateTime end;

  bool contains(DateTime date) => !date.isBefore(start) && date.isBefore(end);
}
