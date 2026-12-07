import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

class FailingWalletRepository implements WalletRepository {
  @override
  Future<WalletSummary> loadSummary() async {
    await Future<void>.delayed(
      const Duration(seconds: 2),
    );

    throw Exception('Sin conexión');
  }

  @override
  Stream<WalletSummary> watchSummary() {
    return Stream<WalletSummary>.error(Exception('Sin conexión'));
  }

  @override
  Stream<WalletSummary> watchMonth(DateTime month) {
    return Stream<WalletSummary>.error(Exception('Sin conexión'));
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    throw Exception('Sin conexión');
  }

  @override
  Future<WalletSummary> removeMovement(String movementId) async {
    throw Exception('Sin conexión');
  }

  @override
  Future<WalletSummary> softDelete(String movementId) async {
    throw Exception('Sin conexión');
  }

  @override
  Future<WalletSummary> clearMovements() async {
    throw Exception('Sin conexión');
  }

  @override
  Future<WalletSummary> updateMovement(Movement movement) async {
    throw Exception('Sin conexión');
  }
}
