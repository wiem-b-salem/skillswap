import 'package:flutter_test/flutter_test.dart';
import 'package:skillswap/features/reviews/data/rating_summary.dart';

void main() {
  test('le premier avis donne la moyenne', () {
    final summary = RatingSummary.fromMap(const {}).add(4);

    expect(summary.average, 4);
    expect(summary.count, 1);
  });

  test('la moyenne tient compte des avis précédents', () {
    final summary = const RatingSummary(5, 3).add(1);

    expect(summary.average, 4);
    expect(summary.count, 4);
    expect(summary.toMap(), {'ratingAvg': 4.0, 'ratingCount': 4});
  });
}
