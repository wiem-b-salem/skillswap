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
    required String bookingId,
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
