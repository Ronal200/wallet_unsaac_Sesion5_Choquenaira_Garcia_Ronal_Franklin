import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_firestore_mapper.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/rules/month_range.dart';

/// Repositorio de movimientos sobre Firestore.
///
/// La ruta es `users/{uid}/transactions/{txId}`. El `uid` se obtiene del
/// usuario autenticado, nunca de un parámetro que la interfaz pueda falsificar.
class FirestoreWalletRepository implements WalletRepository {
  FirestoreWalletRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    this.waitForSession = true,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// Si es `true`, las operaciones esperan a que exista una sesión.
  ///
  /// La app crea el repositorio antes de que Firebase Auth termine de
  /// restaurar la sesión; esperar evita leer con un `uid` nulo.
  final bool waitForSession;

  Future<String> _uid() async {
    final current = _auth.currentUser;
    if (current != null) return current.uid;
    if (!waitForSession) {
      throw StateError('No hay una sesión activa para leer Firestore.');
    }
    final user = await _auth.authStateChanges().firstWhere(
      (candidate) => candidate != null,
    );
    return user!.uid;
  }

  CollectionReference<Map<String, dynamic>> _transactions(String uid) {
    return _firestore.collection('users').doc(uid).collection('transactions');
  }

  Query<Map<String, dynamic>> _ordered(String uid) {
    return _transactions(uid).orderBy('date', descending: true);
  }

  /// Convierte la consulta en resumen y oculta la papelera (Reto 2).
  WalletSummary _summary(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final movements = snapshot.docs
        .map(MovementFirestoreMapper.fromSnapshot)
        .where((movement) => !movement.isDeleted)
        .toList(growable: false);
    return WalletSummary(movements: movements);
  }

  @override
  Future<WalletSummary> loadSummary() async {
    final uid = await _uid();
    final snapshot = await _ordered(uid).get();
    return _summary(snapshot);
  }

  @override
  Stream<WalletSummary> watchSummary() async* {
    final uid = await _uid();
    yield* _ordered(uid).snapshots().map(_summary);
  }

  /// Reto 1: rango de fechas sobre un único campo (`date`) y orden descendente.
  /// No requiere índice compuesto: Firestore usa el índice automático.
  @override
  Stream<WalletSummary> watchMonth(DateTime month) async* {
    final uid = await _uid();
    final range = MonthRange(month);
    yield* _transactions(uid)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(range.start))
        .where('date', isLessThan: Timestamp.fromDate(range.end))
        .orderBy('date', descending: true)
        .snapshots()
        .map(_summary);
  }

  /// Reto 3: el repositorio estampa `createdAt`, `updatedAt` y `createdBy`.
  /// El autor sale de la sesión; las reglas verifican que coincida.
  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    final uid = await _uid();
    final now = DateTime.now();
    final stamped = movement.copyWith(
      createdAt: now,
      updatedAt: now,
      createdBy: uid,
    );
    await _transactions(
      uid,
    ).doc(stamped.id).set(MovementFirestoreMapper.toMap(stamped));
    return loadSummary();
  }

  /// Reto 3: actualiza `updatedAt` y nunca envía `createdAt` ni `createdBy`,
  /// de modo que `update()` los deja intactos.
  @override
  Future<WalletSummary> updateMovement(Movement movement) async {
    final uid = await _uid();
    final reference = _transactions(uid).doc(movement.id);
    final existing = await reference.get();

    // Si el documento no existe no se crea nada: no duplica ni falla.
    if (existing.exists) {
      final data = MovementFirestoreMapper.toMap(
        movement.copyWith(updatedAt: DateTime.now()),
      )
        ..remove('createdAt')
        ..remove('createdBy');
      await reference.update(data);
    }
    return loadSummary();
  }

  @override
  Future<WalletSummary> removeMovement(String movementId) async {
    final uid = await _uid();
    await _transactions(uid).doc(movementId).delete();
    return loadSummary();
  }

  /// Reto 2: el documento no se borra; solo se marca. El id se conserva y la
  /// papelera se reconstruye con `where('deletedAt', isNull: false)`.
  @override
  Future<WalletSummary> softDelete(String movementId) async {
    final uid = await _uid();
    final reference = _transactions(uid).doc(movementId);
    final existing = await reference.get();

    if (existing.exists) {
      final now = Timestamp.now();
      await reference.update({'deletedAt': now, 'updatedAt': now});
    }
    return loadSummary();
  }

  @override
  Future<WalletSummary> clearMovements() async {
    final uid = await _uid();
    final snapshot = await _transactions(uid).get();
    final batch = _firestore.batch();
    for (final document in snapshot.docs) {
      batch.delete(document.reference);
    }
    await batch.commit();
    return loadSummary();
  }
}
