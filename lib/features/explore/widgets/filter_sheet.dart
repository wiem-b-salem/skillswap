import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/widgets.dart';
import '../../offers/data/offer_labels.dart';
import '../data/offer_filter.dart';

/// Panneau des filtres ; renvoie le filtre choisi à la fermeture.
class FilterSheet extends StatefulWidget {
  final OfferFilter initial;

  const FilterSheet({super.key, required this.initial});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  static const _ratings = <double>[0, 3, 4];

  late String? _category = widget.initial.category;
  late int _maxPrice = widget.initial.maxPrice;
  late double _minRating = widget.initial.minRating;
  late String? _day = widget.initial.day;

  void _clear() {
    setState(() {
      _category = null;
      _maxPrice = OfferFilter.priceLimit;
      _minRating = 0;
      _day = null;
    });
  }

  void _apply() {
    Navigator.of(context).pop(
      OfferFilter(
        query: widget.initial.query,
        category: _category,
        maxPrice: _maxPrice,
        minRating: _minRating,
        day: _day,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.tr('Filtres'), style: theme.textTheme.titleLarge),
            _title(context.tr('Catégorie')),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final category in OfferLabels.categories)
                  ChoiceChip(
                    label: Text(context.tr(category)),
                    selected: _category == category,
                    onSelected: (selected) => setState(
                      () => _category = selected ? category : null,
                    ),
                  ),
              ],
            ),
            _title(
              context.tr('Prix maximum : {n} crédits', {'n': '$_maxPrice'}),
            ),
            Slider(
              value: _maxPrice.toDouble(),
              min: 1,
              max: OfferFilter.priceLimit.toDouble(),
              divisions: OfferFilter.priceLimit - 1,
              label: '$_maxPrice',
              onChanged: (value) => setState(() => _maxPrice = value.round()),
            ),
            _title(context.tr('Note minimum')),
            Wrap(
              spacing: 8,
              children: [
                for (final rating in _ratings)
                  ChoiceChip(
                    label: Text(
                      rating == 0
                          ? context.tr('Toutes')
                          : '${rating.toInt()}+ ★',
                    ),
                    selected: _minRating == rating,
                    onSelected: (_) => setState(() => _minRating = rating),
                  ),
              ],
            ),
            _title(context.tr('Disponible le')),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final day in OfferLabels.days.entries)
                  ChoiceChip(
                    label: Text(context.tr(day.value)),
                    selected: _day == day.key,
                    onSelected: (selected) =>
                        setState(() => _day = selected ? day.key : null),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: context.tr('Effacer'),
                    outlined: true,
                    onPressed: _clear,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: context.tr('Appliquer'),
                    onPressed: _apply,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}
