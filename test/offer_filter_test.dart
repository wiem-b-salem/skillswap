import 'package:flutter_test/flutter_test.dart';
import 'package:skillswap/core/models/offer_model.dart';
import 'package:skillswap/features/explore/data/offer_filter.dart';

OfferModel offer(
  String id, {
  String title = 'Aide en Flutter',
  String category = 'Programmation',
  String tutorId = 't1',
  int price = 5,
  double rating = 0,
  int ratingCount = 0,
  List<String> days = const ['mon'],
  int day = 1,
}) => OfferModel(
  id: id,
  tutorId: tutorId,
  tutorName: 'Sami',
  title: title,
  category: category,
  description: 'Séance de révision',
  price: price,
  durationMin: 60,
  availableDays: days,
  ratingAvg: rating,
  ratingCount: ratingCount,
  createdAt: DateTime(2026, 12, day),
);

List<String> ids(List<OfferModel> offers) => offers.map((o) => o.id).toList();

void main() {
  test('la recherche ignore les accents et les majuscules', () {
    final maths = offer('a', title: 'Algèbre', category: 'Mathématiques');

    expect(const OfferFilter(query: 'ALGEBRE').matches(maths), true);
    expect(const OfferFilter(query: 'mathematiques sami').matches(maths), true);
    expect(const OfferFilter(query: 'flutter').matches(maths), false);
  });

  test('les filtres se combinent', () {
    final offers = [
      offer('a', price: 3, rating: 4.5, days: const ['mon', 'fri']),
      offer('b', price: 12, rating: 5, days: const ['fri']),
      offer('c', price: 3, rating: 2, days: const ['fri']),
      offer('d', price: 3, rating: 5, category: 'Design', days: const ['fri']),
    ];
    const filter = OfferFilter(
      category: 'Programmation',
      maxPrice: 10,
      minRating: 4,
      day: 'fri',
    );

    expect(filter.activeCount, 4);
    expect(ids(filter.apply(offers)), ['a']);
  });

  test('recommandés : offres payables, puis chères, puis les miennes', () {
    final offers = [
      offer('mine', tutorId: 'moi', rating: 5),
      offer('cher', price: 40, rating: 5),
      offer('ok', price: 5, rating: 3),
      offer('top', price: 5, rating: 4),
    ];

    expect(ids(OfferSorting.recommended(offers, uid: 'moi', credits: 10)), [
      'top',
      'ok',
      'cher',
      'mine',
    ]);
  });

  test('populaires par nombre d\'avis, nouveaux par date', () {
    final offers = [
      offer('a', ratingCount: 1, day: 3),
      offer('b', ratingCount: 8, day: 1),
      offer('c', day: 5),
    ];

    expect(ids(OfferSorting.popular(offers)), ['b', 'a', 'c']);
    expect(ids(OfferSorting.newest(offers)), ['c', 'a', 'b']);
  });
}
