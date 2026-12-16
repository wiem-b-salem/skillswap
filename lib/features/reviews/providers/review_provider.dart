import 'package:flutter/foundation.dart';

import '../../../core/models/review_model.dart';
import '../../../core/models/user_model.dart';
import '../data/review_repository.dart';

class ReviewProvider extends ChangeNotifier {
  ReviewProvider({ReviewRepository? repository})
    : _repository = repository ?? ReviewRepository();

  final ReviewRepository _repository;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  Stream<UserModel?> watchTutor(String tutorId) =>
      _repository.watchTutor(tutorId);

  Stream<List<ReviewModel>> watchTutorReviews(String tutorId) =>
      _repository.watchTutorReviews(tutorId);

  /// Renvoie null si l'avis est enregistré, sinon le message d'erreur
  /// à afficher avec context.tr(...).
  Future<String?> submit({
    required String bookingId,
    required int rating,
    required String comment,
  }) async {
    _isSaving = true;
    notifyListeners();
    try {
      await _repository.submit(
        bookingId: bookingId,
        rating: rating,
        comment: comment,
      );
      return null;
    } on ReviewNotAllowedException {
      return 'Tu ne peux pas évaluer cette séance.';
    } catch (e) {
      debugPrint('ERREUR AVIS : $e');
      return 'Une erreur est survenue. Réessaie.';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
