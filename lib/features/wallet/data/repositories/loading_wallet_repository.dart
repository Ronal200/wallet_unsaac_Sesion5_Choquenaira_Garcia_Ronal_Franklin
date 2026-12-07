import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

class LoadingWalletRepository implements WalletRepository {
  @override
  Future<WalletSummary> loadSummary() async {
    await Future<void>.delayed(
      const Duration(seconds: 15),
    );

    return const WalletSummary(movements: []);
  }

  @override
  Stream<WalletSummary> watchSummary() async* {
    yield await loadSummary();
  }

  @override
  Stream<WalletSummary> watchMonth(DateTime month) async* {
    yield await loadSummary();
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    return loadSummary();
  }

  @override
  Future<WalletSummary> removeMovement(String movementId) async {
    return loadSummary();
  }

  @override
  Future<WalletSummary> softDelete(String movementId) async {
    return loadSummary();
  }

  @override
  Future<WalletSummary> clearMovements() async {
    return loadSummary();
  }

  @override
  Future<WalletSummary> updateMovement(Movement movement) async {
    return loadSummary();
  }
}
