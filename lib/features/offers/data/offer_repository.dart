import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/cache/local_cache.dart';
import '../../../core/models/offer_model.dart';

class OfferRepository {
  final FirebaseFirestore _db;

  OfferRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _offers =>
      _db.collection('offers');

  /// Identifiant d'une nouvelle offre, créé avant l'enregistrement : un second
  /// essai après une coupure réseau ne crée donc pas de doublon.
  String newId() => _offers.doc().id;

  /// Offres actives de tous les tuteurs, de la plus récente à la plus ancienne.
  Stream<List<OfferModel>> watchActiveOffers() =>
      _watch('offers_active', _offers.where('isActive', isEqualTo: true));

  /// Offres d'un tuteur, actives ou non.
  Stream<List<OfferModel>> watchTutorOffers(String tutorId) =>
      _watch(
        'offers_tutor_$tutorId',
        _offers.where('tutorId', isEqualTo: tutorId),
      );

  Stream<OfferModel?> watchOffer(String id) {
    return _offers.doc(id).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : OfferModel.fromMap(data, doc.id);
    });
  }

  Future<void> create(OfferModel offer) =>
      _offers.doc(offer.id).set(offer.toMap());

  /// Met à jour le contenu de l'offre, sans toucher à sa note ni à son état.
  Future<void> update(OfferModel offer) {
    return _offers.doc(offer.id).update({
      'title': offer.title,
      'category': offer.category,
      'description': offer.description,
      'price': offer.price,
      'durationMin': offer.durationMin,
      'level': offer.level,
      'mode': offer.mode,
      'location': offer.location,
      'availableDays': offer.availableDays,
    });
  }

  Future<void> setActive(String id, bool isActive) =>
      _offers.doc(id).update({'isActive': isActive});

  // Le tri se fait dans l'application : aucun index Firestore à créer.
  Stream<List<OfferModel>> _watch(
    String cacheKey,
    Query<Map<String, dynamic>> query,
  ) {
    return LocalCache.watch(
      key: cacheKey,
      query: query,
      fromMap: OfferModel.fromMap,
    ).map(
      (offers) => offers..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    );
  }
}
