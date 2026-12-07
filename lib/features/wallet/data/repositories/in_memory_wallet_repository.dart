import 'dart:async';

import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/rules/month_range.dart';

/// Implementación de demostración con datos en memoria.
///
/// Simula latencia de red para que la interfaz muestre un estado de carga real.
/// No guarda cambios: los datos se reinician al cerrar la aplicación.
/// Expone un stream local con la misma forma que usa Firestore.
class InMemoryWalletRepository implements WalletRepository {
  InMemoryWalletRepository({
    this.latency = const Duration(milliseconds: 350),
    List<Movement>? movements,
  }) : _movements = List<Movement>.of(movements ?? _demoMovements);

  final Duration latency;

  /// Lista propia y mutable (incluye los movimientos en la papelera).
  final List<Movement> _movements;

  final StreamController<WalletSummary> _changes =
      StreamController<WalletSummary>.broadcast();

  /// Reto 2: movimientos borrados lógicamente. Se conservan con su id.
  List<Movement> get trash => List<Movement>.unmodifiable(
        _movements.where((movement) => movement.isDeleted),
      );

  @override
  Future<WalletSummary> loadSummary() async {
    await _simulateNetwork();
    return _snapshot();
  }

  @override
  Stream<WalletSummary> watchSummary() async* {
    yield _snapshot();
    yield* _changes.stream;
  }

  /// Reto 1: filtra por mes y ordena por fecha descendente.
  @override
  Stream<WalletSummary> watchMonth(DateTime month) async* {
    yield _monthSnapshot(month);
    yield* _changes.stream.map((_) => _monthSnapshot(month));
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    await _simulateNetwork();
    _movements.add(movement);
    return _publish();
  }

  @override
  Future<WalletSummary> removeMovement(String movementId) async {
    await _simulateNetwork();
    _movements.removeWhere((movement) => movement.id == movementId);
    return _publish();
  }

  /// Reto 2: marca `deletedAt` y `updatedAt`; no quita el movimiento.
  @override
  Future<WalletSummary> softDelete(String movementId) async {
    await _simulateNetwork();

    final index = _movements.indexWhere((item) => item.id == movementId);

    if (index != -1 && !_movements[index].isDeleted) {
      final now = DateTime.now();
      _movements[index] = _movements[index].copyWith(
        deletedAt: now,
        updatedAt: now,
      );
    }

    return _publish();
  }

  @override
  Future<WalletSummary> updateMovement(Movement movement) async {
    await _simulateNetwork();

    final index = _movements.indexWhere((item) => item.id == movement.id);

    // Se reemplaza en la misma posición; si no existe, no se agrega nada.
    if (index != -1) {
      _movements[index] = movement;
    }

    return _publish();
  }

  @override
  Future<WalletSummary> clearMovements() async {
    await _simulateNetwork();
    _movements.clear();
    return _publish();
  }

  Future<void> _simulateNetwork() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
  }

  /// Vista inmutable de los movimientos activos (Reto 2).
  WalletSummary _snapshot() => WalletSummary(
        movements: List<Movement>.unmodifiable(
          _movements.where((movement) => !movement.isDeleted),
        ),
      );

  WalletSummary _monthSnapshot(DateTime month) {
    final range = MonthRange(month);
    final inMonth = _movements
        .where((movement) => !movement.isDeleted && range.contains(movement.date))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return WalletSummary(movements: List<Movement>.unmodifiable(inMonth));
  }

  /// Calcula el resumen y lo emite a quienes observan el stream.
  WalletSummary _publish() {
    final summary = _snapshot();
    if (!_changes.isClosed) {
      _changes.add(summary);
    }
    return summary;
  }

  /// Cierra el canal de cambios cuando la instancia deja de usarse.
  Future<void> dispose() => _changes.close();

  static final List<Movement> _demoMovements = <Movement>[
    Movement(
      id: 'tx-001',
      title: 'Sueldo de prácticas',
      category: 'Trabajo',
      amount: 1200,
      type: MovementType.income,
      date: DateTime(2026, 11, 2),
    ),
    Movement(
      id: 'tx-002',
      title: 'Beca de comedor',
      category: 'Beca',
      amount: 450,
      type: MovementType.income,
      date: DateTime(2026, 11, 3),
    ),
    Movement(
      id: 'tx-003',
      title: 'Venta de apuntes',
      category: 'Ingreso extra',
      amount: 120,
      type: MovementType.income,
      date: DateTime(2026, 11, 5),
    ),
    Movement(
      id: 'tx-004',
      title: 'Pensión universitaria',
      category: 'Educación',
      amount: 350,
      type: MovementType.expense,
      date: DateTime(2026, 11, 4),
    ),
    Movement(
      id: 'tx-005',
      title: 'Pasajes al campus',
      category: 'Transporte',
      amount: 48,
      type: MovementType.expense,
      date: DateTime(2026, 11, 6),
    ),
    Movement(
      id: 'tx-006',
      title: 'Almuerzo en el comedor',
      category: 'Alimentación',
      amount: 7.50,
      type: MovementType.expense,
      date: DateTime(2026, 11, 6),
    ),
    Movement(
      id: 'tx-007',
      title: 'Plan de internet',
      category: 'Servicios',
      amount: 89.90,
      type: MovementType.expense,
      date: DateTime(2026, 11, 7),
    ),
  ];
}
