
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

void main() {
  group('MovementsState', () {
    test('dos MovementsReady con el mismo resumen son iguales', () {
      const summary = WalletSummary(movements: []);

      const state1 = MovementsReady(summary);
      const state2 = MovementsReady(summary);

      expect(state1, equals(state2));
    });
  });
}
