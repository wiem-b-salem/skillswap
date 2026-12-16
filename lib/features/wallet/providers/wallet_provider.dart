import 'package:flutter/foundation.dart';

import '../../../core/models/transaction_model.dart';
import '../data/wallet_repository.dart';

class WalletProvider extends ChangeNotifier {
  WalletProvider({WalletRepository? repository})
    : _repository = repository ?? FirestoreWalletRepository();

  final WalletRepository _repository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Stream<List<TransactionModel>> watchTransactions(String uid) =>
      _repository.watchTransactions(uid);

  /// Recharge avec un paiement simulé : aucun argent réel n'est débité.
  Future<bool> simulateTopUp(String uid, int credits) async {
    if (_isLoading) return false;
    _isLoading = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      await _repository.topUp(uid, credits);
      return true;
    } catch (e) {
      debugPrint('ERREUR RECHARGE : $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
