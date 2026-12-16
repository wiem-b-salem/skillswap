import 'package:flutter/foundation.dart';

import '../../../core/models/offer_model.dart';
import '../data/offer_repository.dart';

class OfferProvider extends ChangeNotifier {
  OfferProvider({OfferRepository? repository})
    : _repository = repository ?? OfferRepository();

  final OfferRepository _repository;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String newId() => _repository.newId();

  Stream<List<OfferModel>> watchActiveOffers() =>
      _repository.watchActiveOffers();

  Stream<List<OfferModel>> watchTutorOffers(String tutorId) =>
      _repository.watchTutorOffers(tutorId);

  Stream<OfferModel?> watchOffer(String id) => _repository.watchOffer(id);

  /// Renvoie true si l'offre a bien été enregistrée.
  Future<bool> save(OfferModel offer, {required bool isNew}) async {
    _isSaving = true;
    notifyListeners();
    final ok = await _try(
      () => isNew ? _repository.create(offer) : _repository.update(offer),
    );
    _isSaving = false;
    notifyListeners();
    return ok;
  }

  Future<bool> setActive(String id, bool isActive) =>
      _try(() => _repository.setActive(id, isActive));

  Future<bool> _try(Future<void> Function() action) async {
    try {
      await action().timeout(const Duration(seconds: 15));
      return true;
    } catch (e) {
      debugPrint('ERREUR OFFRE : $e');
      return false;
    }
  }
}
