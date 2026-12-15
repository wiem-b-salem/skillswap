import 'package:flutter/foundation.dart';

import '../../../core/models/booking_model.dart';
import '../../wallet/data/wallet_repository.dart';
import '../data/booking_repository.dart';
import '../data/booking_rules.dart';

class BookingProvider extends ChangeNotifier {
  BookingProvider({BookingRepository? repository})
    : _repository = repository ?? FirestoreBookingRepository();

  final BookingRepository _repository;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;

  /// Message en français, à afficher avec context.tr(...).
  String? get error => _error;

  Future<BookingModel?> getBooking(String id) => _repository.getBooking(id);

  Stream<BookingModel?> watchBooking(String id) => _repository.watchBooking(id);

  Stream<List<BookingModel>> watchStudentBookings(String uid) =>
      _repository.watchStudentBookings(uid);

  Stream<List<BookingModel>> watchTutorBookings(String uid) =>
      _repository.watchTutorBookings(uid);

  /// Renvoie la réservation enregistrée, ou null en cas d'échec (voir [error]).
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
    BookingModel? booking;
    await _run(() async => booking = await _repository.createBooking(draft));
    return booking;
  }

  /// Renvoie true si le statut a bien changé (sinon voir [error]).
  Future<bool> changeStatus(
    String bookingId,
    String status, {
    String? meetingInfo,
  }) {
    return _run(
      () => _repository.changeStatus(
        bookingId,
        status,
        meetingInfo: meetingInfo,
      ),
    );
  }

  Future<bool> setMeetingInfo(String bookingId, String meetingInfo) =>
      _run(() => _repository.setMeetingInfo(bookingId, meetingInfo));

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (_isLoading) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on InsufficientCreditsException {
      _error = 'Crédits insuffisants.';
    } on InvalidTransitionException {
      _error = 'Cette séance a déjà changé de statut.';
    } catch (e) {
      debugPrint('ERREUR SEANCE : $e');
      _error = 'Une erreur est survenue. Réessaie.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }
}
