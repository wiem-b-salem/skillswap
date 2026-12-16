import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/models/model_constants.dart';
import '../../wallet/data/wallet_repository.dart';
import 'booking_rules.dart';
import 'booking_state_machine.dart';

abstract class BookingRepository {
  /// Atomique : crée la réservation, débite l'élève et ajoute une transaction
  /// `spend`. Lance InsufficientCreditsException si le solde est insuffisant.
  Future<BookingModel> createBooking(BookingModel draft);

  /// Atomique : change le statut et, selon le cas, rembourse l'élève ou
  /// crédite le tuteur. Lance InvalidTransitionException si c'est interdit.
  Future<void> changeStatus(
    String bookingId,
    String status, {
    String? meetingInfo,
  });

  Future<void> setMeetingInfo(String bookingId, String meetingInfo);

  Future<BookingModel?> getBooking(String id);
  Stream<BookingModel?> watchBooking(String id);
  Stream<List<BookingModel>> watchStudentBookings(String studentId);
  Stream<List<BookingModel>> watchTutorBookings(String tutorId);
}

class FirestoreBookingRepository implements BookingRepository {
  final _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _ref(String id) =>
      _db.collection('bookings').doc(id);

  @override
  Future<BookingModel> createBooking(BookingModel draft) async {
    final userRef = _db.collection('users').doc(draft.studentId);
    final bookingRef = _db.collection('bookings').doc();
    final txRef = _db.collection('transactions').doc();
    final data = {...draft.toMap(), 'status': BookingStatus.pending};

    await _db.runTransaction((t) async {
      final snap = await t.get(userRef); // toutes les lectures avant d'écrire
      final credits = (snap.data()?['credits'] as num?)?.toInt() ?? 0;
      if (credits < draft.price) throw const InsufficientCreditsException();

      t.set(bookingRef, data);
      t.update(userRef, {'credits': credits - draft.price});
      t.set(txRef, {
        'userId': draft.studentId,
        'type': TransactionType.spend,
        'amount': -draft.price,
        'bookingId': bookingRef.id,
        'label': draft.offerTitle,
        'createdAt': Timestamp.now(),
      });
    });

    return BookingModel.fromMap(data, bookingRef.id);
  }

  @override
  Future<void> changeStatus(
    String bookingId,
    String status, {
    String? meetingInfo,
  }) async {
    final txRef = _db.collection('transactions').doc();

    await _db.runTransaction((t) async {
      final snap = await t.get(_ref(bookingId));
      final data = snap.data();
      if (data == null) throw const InvalidTransitionException();

      // Statut relu dans la transaction : un double appui ou deux téléphones
      // ne peuvent pas rembourser ou payer deux fois.
      final booking = BookingModel.fromMap(data, snap.id);
      if (!BookingStateMachine.canTransition(booking.status, status)) {
        throw const InvalidTransitionException();
      }

      final changes = <String, dynamic>{'status': status};
      if (meetingInfo != null) changes['meetingInfo'] = meetingInfo;
      t.update(_ref(bookingId), changes);

      final movement = CreditMovement.forStatus(booking, status);
      if (movement == null) return;
      t.update(_db.collection('users').doc(movement.userId), {
        'credits': FieldValue.increment(movement.amount),
      });
      t.set(txRef, {
        'userId': movement.userId,
        'type': movement.type,
        'amount': movement.amount,
        'bookingId': booking.id,
        'label': booking.offerTitle,
        'createdAt': Timestamp.now(),
      });
    });
  }

  @override
  Future<void> setMeetingInfo(String bookingId, String meetingInfo) =>
      _ref(bookingId).update({'meetingInfo': meetingInfo});

  @override
  Future<BookingModel?> getBooking(String id) async {
    final doc = await _ref(id).get();
    final data = doc.data();
    return data == null ? null : BookingModel.fromMap(data, doc.id);
  }

  @override
  Stream<BookingModel?> watchBooking(String id) {
    return _ref(id).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : BookingModel.fromMap(data, doc.id);
    });
  }

  @override
  Stream<List<BookingModel>> watchStudentBookings(String studentId) =>
      _watch('studentId', studentId);

  @override
  Stream<List<BookingModel>> watchTutorBookings(String tutorId) =>
      _watch('tutorId', tutorId);

  // Le tri se fait dans l'application : aucun index Firestore à créer.
  Stream<List<BookingModel>> _watch(String field, String uid) {
    return _db
        .collection('bookings')
        .where(field, isEqualTo: uid)
        .snapshots()
        .map(
          (s) => sortBookings(
            s.docs.map((d) => BookingModel.fromMap(d.data(), d.id)).toList(),
          ),
        );
  }
}

/// Version en mémoire, utilisée par les tests.
class MockBookingRepository implements BookingRepository {
  MockBookingRepository(this._wallet);

  final MockWalletRepository _wallet;
  final List<BookingModel> _bookings = [];
  final _changes = StreamController<void>.broadcast();

  @override
  Future<BookingModel> createBooking(BookingModel draft) async {
    final id = 'b${_bookings.length + 1}';
    _wallet.spend(draft.studentId, draft.price, id, draft.offerTitle);
    final booking = BookingModel.fromMap({
      ...draft.toMap(),
      'status': BookingStatus.pending,
    }, id);
    _bookings.insert(0, booking);
    _changes.add(null);
    return booking;
  }

  @override
  Future<void> changeStatus(
    String bookingId,
    String status, {
    String? meetingInfo,
  }) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index < 0) throw const InvalidTransitionException();
    final booking = _bookings[index];
    if (!BookingStateMachine.canTransition(booking.status, status)) {
      throw const InvalidTransitionException();
    }
    _bookings[index] = booking.copyWith(
      status: status,
      meetingInfo: meetingInfo,
    );
    final movement = CreditMovement.forStatus(booking, status);
    if (movement != null) {
      _wallet.add(
        movement.userId,
        movement.amount,
        type: movement.type,
        bookingId: booking.id,
        label: booking.offerTitle,
      );
    }
    _changes.add(null);
  }

  @override
  Future<void> setMeetingInfo(String bookingId, String meetingInfo) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index < 0) return;
    _bookings[index] = _bookings[index].copyWith(meetingInfo: meetingInfo);
    _changes.add(null);
  }

  BookingModel? _find(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  @override
  Future<BookingModel?> getBooking(String id) async => _find(id);

  @override
  Stream<BookingModel?> watchBooking(String id) async* {
    yield _find(id);
    yield* _changes.stream.map((_) => _find(id));
  }

  @override
  Stream<List<BookingModel>> watchStudentBookings(String studentId) =>
      _watch((b) => b.studentId == studentId);

  @override
  Stream<List<BookingModel>> watchTutorBookings(String tutorId) =>
      _watch((b) => b.tutorId == tutorId);

  Stream<List<BookingModel>> _watch(bool Function(BookingModel) test) async* {
    List<BookingModel> current() =>
        sortBookings(_bookings.where(test).toList());
    yield current();
    yield* _changes.stream.map((_) => current());
  }
}
