import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillswap/core/cache/local_cache.dart';
import 'package:skillswap/core/models/offer_model.dart';

void main() {
  test('une offre garde ses données après passage par le cache', () {
    final date = DateTime(2026, 12, 16, 10, 30);
    final text = encodeDocs({
      'o1': {
        'title': 'Aide en Flutter',
        'price': 5,
        'ratingAvg': 4.5,
        'isActive': true,
        'availableDays': ['mon', 'fri'],
        'createdAt': Timestamp.fromDate(date),
      },
    });

    final (id, map) = decodeDocs(text).single;
    final offer = OfferModel.fromMap(map, id);

    expect(offer.id, 'o1');
    expect(offer.title, 'Aide en Flutter');
    expect(offer.price, 5);
    expect(offer.ratingAvg, 4.5);
    expect(offer.availableDays, ['mon', 'fri']);
    expect(offer.createdAt, date);
  });
}
