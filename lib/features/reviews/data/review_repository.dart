import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/models/model_constants.dart';
import '../../../core/models/review_model.dart';
import '../../../core/models/user_model.dart';
import 'rating_summary.dart';

/// La séance n'est pas terminée, ou un avis existe déjà.
class ReviewNotAllowedException implements Exception {
  const ReviewNotAllowedException();
}

class ReviewRepository {
  final FirebaseFirestore _db;

  ReviewRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  Stream<UserModel?> watchTutor(String tutorId) {
    return _db.collection('users').doc(tutorId).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : UserModel.fromMap(data, doc.id);
    });
  }

  // Le tri se fait dans l'application : aucun index Firestore à créer.
  Stream<List<ReviewModel>> watchTutorReviews(String tutorId) {
    return _db
        .collection('reviews')
        .where('tutorId', isEqualTo: tutorId)
        .snapshots()
        .map((snapshot) {
          final reviews = snapshot.docs
              .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
              .toList();
          reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return reviews;
        });
  }

  /// Atomique : enregistre l'avis, marque la séance comme évaluée et
  /// recalcule la note du tuteur et celle de l'offre.
  Future<void> submit({
    required String bookingId,
    required int rating,
    required String comment,
  }) async {
    final bookingRef = _db.collection('bookings').doc(bookingId);

    await _db.runTransaction((t) async {
      final bookingSnap = await t.get(bookingRef);
      final data = bookingSnap.data();
      if (data == null) throw const ReviewNotAllowedException();
      final booking = BookingModel.fromMap(data, bookingId);
      if (booking.status != BookingStatus.completed || booking.reviewed) {
        throw const ReviewNotAllowedException();
      }

      final tutorRef = _db.collection('users').doc(booking.tutorId);
      final offerRef = _db.collection('offers').doc(booking.offerId);
      final tutor = (await t.get(tutorRef)).data();
      final offer = (await t.get(offerRef)).data();

      // Un seul avis par séance : il porte l'identifiant de la réservation.
      final review = ReviewModel(
        id: bookingId,
        bookingId: bookingId,
        offerId: booking.offerId,
        tutorId: booking.tutorId,
        authorId: booking.studentId,
        authorName: booking.studentName,
        rating: rating,
        comment: comment,
        createdAt: DateTime.now(),
      );
      t.set(_db.collection('reviews').doc(bookingId), review.toMap());
      t.update(bookingRef, {'reviewed': true});
      if (tutor != null) {
        t.update(tutorRef, RatingSummary.fromMap(tutor).add(rating).toMap());
      }
      if (offer != null) {
        t.update(offerRef, RatingSummary.fromMap(offer).add(rating).toMap());
      }
    });
  }
}
