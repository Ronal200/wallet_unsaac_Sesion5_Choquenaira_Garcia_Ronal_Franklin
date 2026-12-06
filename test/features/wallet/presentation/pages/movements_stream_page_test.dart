import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/movements_stream_page.dart';

class _ErrorStreamRepository extends InMemoryWalletRepository {
  _ErrorStreamRepository() : super(latency: Duration.zero);

  @override
  Stream<WalletSummary> watchSummary() {
    return Stream<WalletSummary>.error(Exception('sin permisos'));
  }
}

void main() {
  group('MovementsStreamPage', () {
    testWidgets('muestra espera y luego los movimientos', (tester) async {
      final repository = InMemoryWalletRepository(latency: Duration.zero);

      await tester.pumpWidget(
        MaterialApp(home: MovementsStreamPage(repository: repository)),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Sueldo de prácticas'), findsOneWidget);
    });

    testWidgets('muestra un mensaje cuando el stream falla', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MovementsStreamPage(repository: _ErrorStreamRepository()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('No se pudieron leer los datos.'), findsOneWidget);
    });
  });
}
