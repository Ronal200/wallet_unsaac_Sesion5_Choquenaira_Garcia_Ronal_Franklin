import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_tile.dart';

/// Pantalla de prueba de la Sesión 5.
///
/// Escucha `watchSummary()` con un StreamBuilder: espera, datos y error.
/// En la app final el MovementsBloc sigue siendo el dueño del estado.
class MovementsStreamPage extends StatefulWidget {
  const MovementsStreamPage({super.key, this.repository});

  /// Permite inyectar el repositorio en pruebas. Si es nulo se lee del árbol.
  final WalletRepository? repository;

  @override
  State<MovementsStreamPage> createState() => _MovementsStreamPageState();
}

class _MovementsStreamPageState extends State<MovementsStreamPage> {
  late final Stream<WalletSummary> _stream;

  @override
  void initState() {
    super.initState();
    final repository = widget.repository ?? context.read<WalletRepository>();
    // El stream se crea una sola vez para que no se reinicie en cada build.
    _stream = repository.watchSummary();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('movements_stream_page'),
      appBar: AppBar(title: const Text('Movimientos en vivo')),
      body: StreamBuilder<WalletSummary>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _ErrorView(message: 'No se pudieron leer los datos.');
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final summary = snapshot.data!;
          return _MovementsList(summary: summary);
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 40, color: scheme.error),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _MovementsList extends StatelessWidget {
  const _MovementsList({required this.summary});

  final WalletSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.isEmpty) {
      return const Center(child: Text('Sin movimientos.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: summary.movements.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        return MovementTile(
          movement: summary.movements[index],
          hideAmount: false,
        );
      },
    );
  }
}
