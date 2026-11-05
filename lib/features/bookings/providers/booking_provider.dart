import 'package:flutter/foundation.dart';

import '../../../core/models/booking_model.dart';
import '../../wallet/data/wallet_repository.dart';
import '../data/booking_repository.dart';

class BookingProvider extends ChangeNotifier {
  BookingProvider({BookingRepository? repository})
      : _repository = repository ?? FirestoreBookingRepository();

  final BookingRepository _repository;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Returns the saved booking, or null if it failed (see [error]).
  Future<BookingModel?> createBooking(BookingModel draft) async {
    if (draft.price <= 0) {
      _error = 'Prix invalide.';
      notifyListeners();
      return null;
    }
    if (draft.tutorId == draft.studentId) {
      _error = 'Tu ne peux pas réserver ta propre offre.';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      return await _repository.createBooking(draft);
    } on InsufficientCreditsException {
      _error = 'Crédits insuffisants.';
      return null;
    } catch (_) {
      _error = 'Une erreur est survenue. Réessaie.';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}