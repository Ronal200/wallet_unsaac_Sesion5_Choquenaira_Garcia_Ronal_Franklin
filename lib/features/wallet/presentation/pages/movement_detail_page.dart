import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Detalle de un movimiento, alcanzado con una ruta que recibe `:id`.
class MovementDetailPage extends StatelessWidget {
  const MovementDetailPage({super.key, required this.id});

  final String id;

  Movement? _find(MovementsState state) {
    if (state is! MovementsReady) return null;
    for (final movement in state.summary.movements) {
      if (movement.id == id) return movement;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detalle del movimiento',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: BlocBuilder<MovementsBloc, MovementsState>(
        builder: (context, state) {
          if (state is MovementsInitial || state is MovementsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final movement = _find(state);
          if (movement == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 56,
                      color: scheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No encontramos el movimiento',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'El identificador «$id» no existe en la billetera.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.tonal(
                      onPressed: () => context.pop(),
                      child: const Text('Volver a la billetera'),
                    ),
                  ],
                ),
              ),
            );
          }
          final accent = movement.isIncome ? scheme.primary : scheme.error;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: accent.withValues(alpha: 0.12),
                            child: Icon(
                              movement.isIncome
                                  ? Icons.south_west_rounded
                                  : Icons.north_east_rounded,
                              color: accent,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  movement.title,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  movement.category,
                                  style: TextStyle(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '${movement.isIncome ? '+' : '-'} '
                        '${MoneyFormat.soles(movement.amount)}',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        movement.isIncome ? 'Ingreso' : 'Egreso',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.tag_rounded),
                      title: const Text('Identificador'),
                      subtitle: Text(movement.id),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: const Text('Fecha'),
                      subtitle: Text(formatShortDate(movement.date)),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.category_outlined),
                      title: const Text('Categoría'),
                      subtitle: Text(movement.category),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Ruta: /movement/${movement.id}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
    );
  }
}
