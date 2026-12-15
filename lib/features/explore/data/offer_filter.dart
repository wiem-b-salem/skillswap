import '../../../core/models/offer_model.dart';

/// Critères de recherche des offres (Accueil et Explorer).
class OfferFilter {
  static const int priceLimit = 50;

  final String query;
  final String? category;
  final int maxPrice;
  final double minRating;
  final String? day;

  const OfferFilter({
    this.query = '',
    this.category,
    this.maxPrice = priceLimit,
    this.minRating = 0,
    this.day,
  });

  /// Nombre de filtres actifs, sans compter le texte recherché.
  int get activeCount => [
    category != null,
    maxPrice < priceLimit,
    minRating > 0,
    day != null,
  ].where((active) => active).length;

  OfferFilter withQuery(String value) => OfferFilter(
    query: value,
    category: category,
    maxPrice: maxPrice,
    minRating: minRating,
    day: day,
  );

  List<OfferModel> apply(List<OfferModel> offers) =>
      offers.where(matches).toList();

  bool matches(OfferModel offer) {
    if (category != null && offer.category != category) return false;
    if (offer.price > maxPrice) return false;
    if (offer.ratingAvg < minRating) return false;
    if (day != null && !offer.availableDays.contains(day)) return false;

    final text = normalize(
      '${offer.title} ${offer.description} ${offer.category} ${offer.tutorName}',
    );
    return normalize(query)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .every(text.contains);
  }

  /// Minuscules et sans accents : « mathematiques » trouve « Mathématiques ».
  static String normalize(String value) {
    const accents = {
      'à': 'a',
      'â': 'a',
      'ä': 'a',
      'ç': 'c',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'î': 'i',
      'ï': 'i',
      'ô': 'o',
      'ö': 'o',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
    };
    return value.toLowerCase().split('').map((c) => accents[c] ?? c).join();
  }
}

/// Ordres d'affichage des onglets de l'Accueil.
abstract final class OfferSorting {
  /// Offres des autres d'abord, puis celles que l'élève peut payer,
  /// puis les mieux notées et les plus récentes.
  static List<OfferModel> recommended(
    List<OfferModel> offers, {
    required String? uid,
    required int credits,
  }) {
    int rank(OfferModel offer) {
      if (offer.tutorId == uid) return 2;
      return offer.price <= credits ? 0 : 1;
    }

    return [...offers]..sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      if (byRank != 0) return byRank;
      final byRating = b.ratingAvg.compareTo(a.ratingAvg);
      return byRating != 0 ? byRating : _newestFirst(a, b);
    });
  }

  /// Les offres les plus évaluées d'abord.
  static List<OfferModel> popular(List<OfferModel> offers) {
    return [...offers]..sort((a, b) {
      final byCount = b.ratingCount.compareTo(a.ratingCount);
      if (byCount != 0) return byCount;
      final byRating = b.ratingAvg.compareTo(a.ratingAvg);
      return byRating != 0 ? byRating : _newestFirst(a, b);
    });
  }

  static List<OfferModel> newest(List<OfferModel> offers) =>
      [...offers]..sort(_newestFirst);

  static int _newestFirst(OfferModel a, OfferModel b) =>
      b.createdAt.compareTo(a.createdAt);
}
