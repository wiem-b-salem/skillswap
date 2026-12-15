import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/offer_model.dart';

abstract class OfferLookup {
  Future<OfferModel?> getOffer(String offerId);
}

class FirestoreOfferLookup implements OfferLookup {
  @override
  Future<OfferModel?> getOffer(String offerId) async {
    final doc = await FirebaseFirestore.instance
        .collection('offers')
        .doc(offerId)
        .get();
    final data = doc.data();
    return data == null ? null : OfferModel.fromMap(data, doc.id);
  }
}

/// Fake offer so the booking screen can be tested before Eya's work is merged.
class MockOfferLookup implements OfferLookup {
  @override
  Future<OfferModel?> getOffer(String offerId) async {
    return OfferModel(
      id: offerId,
      tutorId: 'tutor-mock',
      tutorName: 'Tuteur Test',
      title: 'Aide en Flutter',
      category: 'Programmation',
      description: 'Offre de test',
      price: 3,
      durationMin: 60,
      availableDays: const ['mon', 'wed', 'fri'],
      createdAt: DateTime.now(),
    );
  }
}