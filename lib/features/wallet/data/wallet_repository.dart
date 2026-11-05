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
    return _db.collection('users').doc(uid).snapshots().map(
          (doc) => (doc.data()?['credits'] as num?)?.toInt() ?? 0,
        );
  }

  @override
  Stream<List<TransactionModel>> watchTransactions(String uid) {
    return _db
        .collection('transactions')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => TransactionModel.fromMap(d.data(), d.id))
            .toList());
  }
}

/// In-memory version for developing screens before Firebase is wired.
class MockWalletRepository implements WalletRepository {
  MockWalletRepository({int initialBalance = 10}) : _balance = initialBalance;

  int _balance;
  final List<TransactionModel> _txs = [];
  final _changes = StreamController<void>.broadcast();

  /// Used by MockBookingRepository.
    void spend(String uid, int amount, String bookingId, String label) {
    if (_balance < amount) throw const InsufficientCreditsException();
    _balance -= amount;
    _txs.insert(
      0,
      TransactionModel(
        id: 'tx${_txs.length + 1}',
        userId: uid,
        type: TransactionType.spend,
        amount: -amount,
        bookingId: bookingId,
        label: label,
        createdAt: DateTime.now(),
      ),
    );
    _changes.add(null);
  }

  @override
  Stream<int> watchBalance(String uid) async* {
    yield _balance;
    yield* _changes.stream.map((_) => _balance);
  }

  @override
  Stream<List<TransactionModel>> watchTransactions(String uid) async* {
    yield List.of(_txs);
    yield* _changes.stream.map((_) => List.of(_txs));
  }
}