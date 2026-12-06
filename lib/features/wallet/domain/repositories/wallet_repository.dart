import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Contrato de la capa de datos.
///
/// La presentación y el dominio dependen de esta abstracción, nunca de una
/// implementación concreta. En la Sesión 5 la implementación de Firestore
/// sustituye a la de memoria sin tocar la interfaz.
///
/// Cada operación devuelve el resumen actualizado. Esa decisión mantiene al
/// bloc libre de cálculos y permite probar el repositorio por separado.
abstract interface class WalletRepository {
  /// Lee el resumen completo de la billetera.
  Future<WalletSummary> loadSummary();

  /// Observa el resumen y recibe una nueva emisión después de cada cambio.
  ///
  /// Es la operación que usa Firestore con `snapshots()` y la que permite que
  /// la interfaz reaccione sin volver a pedir los datos a mano.
  Stream<WalletSummary> watchSummary();

  /// Registra un movimiento y devuelve el resumen resultante.
  Future<WalletSummary> addMovement(Movement movement);

  /// Si el identificador no existe, la operación no falla: es idempotente.
  Future<WalletSummary> removeMovement(String movementId);

  /// Vacía el historial y devuelve el resumen resultante.
  Future<WalletSummary> clearMovements();

  /// Reemplaza el movimiento que tenga el mismo identificador y devuelve el
  /// resumen resultante. Si el identificador no existe, no falla ni duplica.
  Future<WalletSummary> updateMovement(Movement movement);
}
