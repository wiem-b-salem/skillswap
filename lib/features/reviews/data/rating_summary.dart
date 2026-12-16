/// Note moyenne et nombre d'avis d'un tuteur ou d'une offre.
class RatingSummary {
  final double average;
  final int count;

  const RatingSummary(this.average, this.count);

  factory RatingSummary.fromMap(Map<String, dynamic> map) => RatingSummary(
    (map['ratingAvg'] as num?)?.toDouble() ?? 0,
    (map['ratingCount'] as num?)?.toInt() ?? 0,
  );

  /// Nouvelle moyenne après l'ajout d'une note.
  RatingSummary add(int rating) =>
      RatingSummary((average * count + rating) / (count + 1), count + 1);

  Map<String, dynamic> toMap() => {'ratingAvg': average, 'ratingCount': count};
}
