import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Contrato de la capa de datos.
///
/// La presentación y el dominio dependen de esta abstracción, nunca de una
/// implementación concreta. Cada operación devuelve el resumen actualizado.
abstract interface class WalletRepository {
  /// Lee el resumen completo de la billetera (solo movimientos activos).
  Future<WalletSummary> loadSummary();

  /// Observa el resumen y recibe una nueva emisión después de cada cambio.
  Stream<WalletSummary> watchSummary();

  /// Reto 1: observa los movimientos de un mes, ordenados por fecha
  /// descendente. `month` puede ser cualquier día del mes deseado.
  Stream<WalletSummary> watchMonth(DateTime month);

  /// Registra un movimiento y devuelve el resumen resultante.
  Future<WalletSummary> addMovement(Movement movement);

  /// Si el identificador no existe, la operación no falla: es idempotente.
  Future<WalletSummary> removeMovement(String movementId);

  /// Reto 2: marca el movimiento como borrado (`deletedAt`) sin eliminarlo.
  /// Desaparece del resumen pero el documento y su id se conservan.
  Future<WalletSummary> softDelete(String movementId);

  /// Vacía el historial y devuelve el resumen resultante.
  Future<WalletSummary> clearMovements();

  /// Reemplaza el movimiento que tenga el mismo identificador y devuelve el
  /// resumen resultante. Si el identificador no existe, no falla ni duplica.
  Future<WalletSummary> updateMovement(Movement movement);
}
