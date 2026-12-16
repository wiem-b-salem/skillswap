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
