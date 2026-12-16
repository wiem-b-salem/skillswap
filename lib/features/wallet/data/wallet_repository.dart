import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/model_constants.dart';
import '../../../core/models/transaction_model.dart';

class InsufficientCreditsException implements Exception {
  const InsufficientCreditsException();

  @override
  String toString() => 'Not enough credits';
}

abstract class WalletRepository {
  Stream<int> watchBalance(String uid);
  Stream<List<TransactionModel>> watchTransactions(String uid);

  /// Atomique : ajoute les crédits et une transaction `topup`.
  Future<void> topUp(String uid, int credits);
}

class FirestoreWalletRepository implements WalletRepository {
  final _db = FirebaseFirestore.instance;

  @override
  Stream<int> watchBalance(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => (doc.data()?['credits'] as num?)?.toInt() ?? 0);
  }

  // Le tri se fait dans l'application : aucun index Firestore à créer.
  @override
  Stream<List<TransactionModel>> watchTransactions(String uid) {
    return _db
        .collection('transactions')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((s) {
          final transactions = s.docs
              .map((d) => TransactionModel.fromMap(d.data(), d.id))
              .toList();
          transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return transactions;
        });
  }

  @override
  Future<void> topUp(String uid, int credits) async {
    final userRef = _db.collection('users').doc(uid);
    final txRef = _db.collection('transactions').doc();

    await _db.runTransaction((t) async {
      final snap = await t.get(userRef);
      final balance = (snap.data()?['credits'] as num?)?.toInt() ?? 0;
      t.update(userRef, {'credits': balance + credits});
      t.set(txRef, {
        'userId': uid,
        'type': TransactionType.topup,
        'amount': credits,
        'label': 'Recharge',
        'createdAt': Timestamp.now(),
      });
    });
  }
}

/// Version en mémoire, utilisée par les tests.
class MockWalletRepository implements WalletRepository {
  MockWalletRepository({this.initialBalance = 10});

  final int initialBalance;
  final Map<String, int> _balances = {};
  final List<TransactionModel> _txs = [];
  final _changes = StreamController<void>.broadcast();

  int _balance(String uid) => _balances[uid] ?? initialBalance;

  void spend(String uid, int amount, String bookingId, String label) {
    if (_balance(uid) < amount) throw const InsufficientCreditsException();
    add(
      uid,
      -amount,
      type: TransactionType.spend,
      bookingId: bookingId,
      label: label,
    );
  }

  void add(
    String uid,
    int amount, {
    required String type,
    String? bookingId,
    required String label,
  }) {
    _balances[uid] = _balance(uid) + amount;
    _txs.insert(
      0,
      TransactionModel(
        id: 'tx${_txs.length + 1}',
        userId: uid,
        type: type,
        amount: amount,
        bookingId: bookingId,
        label: label,
        createdAt: DateTime.now(),
      ),
    );
    _changes.add(null);
  }

  @override
  Future<void> topUp(String uid, int credits) async =>
      add(uid, credits, type: TransactionType.topup, label: 'Recharge');

  List<TransactionModel> _of(String uid) =>
      _txs.where((t) => t.userId == uid).toList();

  @override
  Stream<int> watchBalance(String uid) async* {
    yield _balance(uid);
    yield* _changes.stream.map((_) => _balance(uid));
  }

  @override
  Stream<List<TransactionModel>> watchTransactions(String uid) async* {
    yield _of(uid);
    yield* _changes.stream.map((_) => _of(uid));
  }
}
