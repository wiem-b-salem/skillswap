import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/models/model_constants.dart';
import '../../wallet/data/wallet_repository.dart';

abstract class BookingRepository {
  /// Atomic: creates the booking, debits the student, logs a `spend`
  /// transaction. Throws InsufficientCreditsException if balance < price.
  Future<BookingModel> createBooking(BookingModel draft);

  Future<BookingModel?> getBooking(String id);
  Stream<List<BookingModel>> watchStudentBookings(String studentId);
  Stream<List<BookingModel>> watchTutorBookings(String tutorId);
}

class FirestoreBookingRepository implements BookingRepository {
  final _db = FirebaseFirestore.instance;

  @override
  Future<BookingModel> createBooking(BookingModel draft) async {
    final userRef = _db.collection('users').doc(draft.studentId);
    final bookingRef = _db.collection('bookings').doc();
    final txRef = _db.collection('transactions').doc();
    final data = {...draft.toMap(), 'status': BookingStatus.pending};

    await _db.runTransaction((t) async {
      final snap = await t.get(userRef); // all reads before writes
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
  Future<BookingModel?> getBooking(String id) async {
    final doc = await _db.collection('bookings').doc(id).get();
    final data = doc.data();
    return data == null ? null : BookingModel.fromMap(data, doc.id);
  }

  @override
  Stream<List<BookingModel>> watchStudentBookings(String studentId) =>
      _watch('studentId', studentId);

  @override
  Stream<List<BookingModel>> watchTutorBookings(String tutorId) =>
      _watch('tutorId', tutorId);

  Stream<List<BookingModel>> _watch(String field, String uid) {
    return _db
        .collection('bookings')
        .where(field, isEqualTo: uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => BookingModel.fromMap(d.data(), d.id)).toList());
  }
}

class MockBookingRepository implements BookingRepository {
  MockBookingRepository(this._wallet);

  final MockWalletRepository _wallet;
  final List<BookingModel> _bookings = [];
  final _changes = StreamController<void>.broadcast();

  @override
  Future<BookingModel> createBooking(BookingModel draft) async {
    final id = 'b${_bookings.length + 1}';
    _wallet.spend(draft.studentId, draft.price, id, draft.offerTitle); // throws if too poor
    final booking = BookingModel.fromMap(
      {...draft.toMap(), 'status': BookingStatus.pending},
      id,
    );
    _bookings.insert(0, booking);
    _changes.add(null);
    return booking;
  }

  @override
  Future<BookingModel?> getBooking(String id) async {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  @override
  Stream<List<BookingModel>> watchStudentBookings(String studentId) =>
      _watch((b) => b.studentId == studentId);

  @override
  Stream<List<BookingModel>> watchTutorBookings(String tutorId) =>
      _watch((b) => b.tutorId == tutorId);

  Stream<List<BookingModel>> _watch(bool Function(BookingModel) test) async* {
    List<BookingModel> current() => _bookings.where(test).toList();
    yield current();
    yield* _changes.stream.map((_) => current());
  }
}