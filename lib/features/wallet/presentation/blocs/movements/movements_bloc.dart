import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Bloc que gobierna el resumen de movimientos de Wallet UNSAAC.
///
/// Recibe intenciones (MovementsEvent), consulta el repositorio y emite
/// estados (MovementsState). No conoce widgets, BuildContext ni Firebase.
class MovementsBloc extends Bloc<MovementsEvent, MovementsState> {
  MovementsBloc({
    required this._repository,
  }) : super(const MovementsInitial()) {
    on<MovementsStarted>(_onStarted);
    on<MovementAdded>(_onAdded);
    on<MovementUpdated>(_onUpdated);
    on<MovementRemoved>(_onRemoved);
    on<MovementsCleared>(_onCleared);
    on<MovementsFilterChanged>(_onFilterChanged);
  }

  final WalletRepository _repository;

  /// Mensajes estables que la interfaz puede mostrar.
  static const String loadFailureMessage =
      'No se pudieron cargar los movimientos.';

  static const String addFailureMessage =
      'No se pudo registrar el movimiento.';

  static const String updateFailureMessage =
      'No se pudo actualizar el movimiento.';

  static const String removeFailureMessage =
      'No se pudo eliminar el movimiento.';

  static const String clearFailureMessage =
      'No se pudo vaciar el historial.';

  /// Maneja la carga inicial del resumen.
  Future<void> _onStarted(
    MovementsStarted event,
    Emitter<MovementsState> emit,
  ) async {
    if (emit.isDone) return;

    // El filtro se conserva aunque la carga pase por Loading.
    final filter = state.lastKnownReady?.filter ?? MovementFilter.all;

    emit(const MovementsLoading());

    await _execute(
      emit,
      loadFailureMessage,
      _repository.loadSummary,
      filter: filter,
    );
  }

  /// Maneja el registro de un movimiento.
  ///
  /// Si ya hay un resumen visible, primero emite una copia con
  /// isSaving: true para que la lista no desaparezca durante el guardado.
  Future<void> _onAdded(
    MovementAdded event,
    Emitter<MovementsState> emit,
  ) async {
    if (emit.isDone) return;

    final current = state.lastKnownReady;

    if (current != null) {
      emit(current.copyWith(isSaving: true));
    }

    await _execute(
      emit,
      addFailureMessage,
      () => _repository.addMovement(event.movement),
    );
  }

  /// Maneja la edición de un movimiento.
  Future<void> _onUpdated(
    MovementUpdated event,
    Emitter<MovementsState> emit,
  ) {
    return _execute(
      emit,
      updateFailureMessage,
      () => _repository.updateMovement(event.movement),
    );
  }

  /// Maneja la eliminación de un movimiento.
  Future<void> _onRemoved(
    MovementRemoved event,
    Emitter<MovementsState> emit,
  ) {
    return _execute(
      emit,
      removeFailureMessage,
      () => _repository.removeMovement(event.movementId),
    );
  }

  /// Maneja la limpieza del historial.
  Future<void> _onCleared(
    MovementsCleared event,
    Emitter<MovementsState> emit,
  ) {
    return _execute(
      emit,
      clearFailureMessage,
      _repository.clearMovements,
    );
  }

  /// Cambia el filtro de la lista.
  ///
  /// Solo tiene sentido si ya hay un resumen (Ready, o un fallo que conserva
  /// la lista). En Initial o Loading se ignora.
  void _onFilterChanged(
    MovementsFilterChanged event,
    Emitter<MovementsState> emit,
  ) {
    final current = state.lastKnownReady;

    if (current == null) return;

    emit(current.copyWith(filter: event.filter));
  }

  /// Patrón común de las operaciones:
  /// ejecutar, emitir el resumen o emitir un estado de error.
  ///
  /// Se comprueba emit.isDone antes y después del await para evitar
  /// emitir estados cuando el Bloc ya se ha cerrado.
  Future<void> _execute(
    Emitter<MovementsState> emit,
    String failureMessage,
    Future<WalletSummary> Function() operation, {
    MovementFilter? filter,
  }) async {
    if (emit.isDone) return;

    try {
      final summary = await operation();

      if (emit.isDone) return;

      // El filtro activo se conserva al agregar, editar, eliminar, etc.
      emit(
        MovementsReady(
          summary,
          filter: filter ?? state.lastKnownReady?.filter ?? MovementFilter.all,
        ),
      );
    } on Exception {
      if (emit.isDone) return;

      // Si había lista visible, se conserva (con isSaving en false) para que
      // la pantalla no la pierda; si no, el fallo viene sin datos previos.
      emit(
        MovementsFailure(
          failureMessage,
          lastReady: state.lastKnownReady?.copyWith(isSaving: false),
        ),
      );
    }
  }
}
