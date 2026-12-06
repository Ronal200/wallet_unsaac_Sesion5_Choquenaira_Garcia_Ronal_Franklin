import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Filtro de la lista por tipo de movimiento.
///
/// Pertenece a la presentación: el dominio no sabe qué está mirando el usuario.
enum MovementFilter { all, income, expense }

/// Estados que el MovementsBloc puede emitir.
///
/// La jerarquía es sellada y exclusiva: en un instante el bloc está en una de
/// estas cuatro situaciones, nunca en dos. Cada subtipo lleva solo los datos
/// que necesita, de modo que la interfaz no tenga que revisar banderas
/// opcionales ni desreferenciar valores nulos.
sealed class MovementsState extends Equatable {
  const MovementsState();

  @override
  List<Object?> get props => const [];
}

/// Estado anterior a la primera carga.
final class MovementsInitial extends MovementsState {
  const MovementsInitial();
}

/// Hay una operación de lectura en curso.
final class MovementsLoading extends MovementsState {
  const MovementsLoading();
}

/// El resumen está disponible para pintarse.
final class MovementsReady extends MovementsState {
  const MovementsReady(
    this.summary, {
    this.isSaving = false,
    this.filter = MovementFilter.all,
  });

  final WalletSummary summary;

  /// Hay un guardado en curso: la lista sigue visible.
  final bool isSaving;

  /// Filtro activo de la lista. No altera el resumen ni el saldo.
  final MovementFilter filter;

  /// Movimientos que la lista debe mostrar según el [filter].
  List<Movement> get visibleMovements => switch (filter) {
        MovementFilter.all => summary.movements,
        MovementFilter.income => summary.movements
            .where((movement) => movement.isIncome)
            .toList(growable: false),
        MovementFilter.expense => summary.movements
            .where((movement) => !movement.isIncome)
            .toList(growable: false),
      };

  MovementsReady copyWith({
    WalletSummary? summary,
    bool? isSaving,
    MovementFilter? filter,
  }) {
    return MovementsReady(
      summary ?? this.summary,
      isSaving: isSaving ?? this.isSaving,
      filter: filter ?? this.filter,
    );
  }

  @override
  List<Object?> get props => [summary, isSaving, filter];
}

/// La última operación falló; [message] es apto para mostrarse al usuario.
///
/// [lastReady] conserva el último estado listo conocido (con isSaving en
/// false). Si es null, el fallo ocurrió sin datos previos (carga inicial) y la
/// pantalla muestra la vista de error completa. Si no es null, la lista sigue
/// visible y solo se avisa del error.
final class MovementsFailure extends MovementsState {
  const MovementsFailure(this.message, {this.lastReady});

  final String message;
  final MovementsReady? lastReady;

  @override
  List<Object?> get props => [message, lastReady];
}

/// Acceso común al último resumen conocido, esté el bloc listo o en error.
extension MovementsStateX on MovementsState {
  MovementsReady? get lastKnownReady => switch (this) {
        MovementsReady ready => ready,
        MovementsFailure(:final lastReady) => lastReady,
        _ => null,
      };
}
