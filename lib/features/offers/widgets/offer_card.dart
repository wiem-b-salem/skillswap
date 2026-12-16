import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/offer_model.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

/// Carte d'une offre ; un appui ouvre son détail.
class OfferCard extends StatelessWidget {
  final OfferModel offer;
  final bool isMine;

  const OfferCard({super.key, required this.offer, this.isMine = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = offer.tutorName.isEmpty
        ? '?'
        : offer.tutorName.substring(0, 1).toUpperCase();

    return AppCard(
      onTap: () => Navigator.of(
        context,
      ).pushNamed(AppRoutes.offerDetail, arguments: offer.id),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: theme.colorScheme.primary,
            child: Text(
              initial,
              style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${isMine ? context.tr('Ton offre') : offer.tutorName} · ${context.tr(offer.category)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      context.tr('{n} crédits', {'n': '${offer.price}'}),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${offer.durationMin} min',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (offer.ratingCount > 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${offer.ratingAvg.toStringAsFixed(1)} (${offer.ratingCount})',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
