import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/model_constants.dart';
import '../../../core/models/offer_model.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/offer_labels.dart';
import '../providers/offer_provider.dart';

class OfferDetailScreen extends StatefulWidget {
  final String offerId;

  const OfferDetailScreen({super.key, required this.offerId});

  @override
  State<OfferDetailScreen> createState() => _OfferDetailScreenState();
}

class _OfferDetailScreenState extends State<OfferDetailScreen> {
  late Stream<OfferModel?> _offer;

  @override
  void initState() {
    super.initState();
    _offer = _load();
  }

  Stream<OfferModel?> _load() =>
      context.read<OfferProvider>().watchOffer(widget.offerId);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<OfferModel?>(
      stream: _offer,
      builder: (context, snapshot) {
        final offer = snapshot.data;
        final Widget body;
        if (snapshot.hasError) {
          debugPrint('ERREUR DETAIL OFFRE : ${snapshot.error}');
          body = ErrorView(
            message: context.tr('Impossible de charger les offres.'),
            retryLabel: context.tr('Réessayer'),
            onRetry: () => setState(() => _offer = _load()),
          );
        } else if (snapshot.connectionState == ConnectionState.waiting) {
          body = const LoadingIndicator();
        } else if (offer == null) {
          body = EmptyState(
            icon: Icons.search_off,
            title: context.tr('Offre introuvable'),
          );
        } else {
          body = _details(offer);
        }

        return Scaffold(
          appBar: AppBar(title: Text(context.tr("Détail de l'offre"))),
          body: body,
          bottomNavigationBar: offer == null ? null : _bookingBar(offer),
        );
      },
    );
  }

  Widget _details(OfferModel offer) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w600,
    );
    final initial = offer.tutorName.isEmpty
        ? '?'
        : offer.tutorName.substring(0, 1).toUpperCase();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          offer.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Chip(label: Text(context.tr(offer.category))),
        ),
        const SizedBox(height: 12),
        AppCard(
          onTap: () => Navigator.of(
            context,
          ).pushNamed(AppRoutes.tutorProfile, arguments: offer.tutorId),
          child: Row(
            children: [
              Hero(
                tag: 'tutor-${offer.tutorId}',
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: theme.colorScheme.primary,
                  child: Text(
                    initial,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(offer.tutorName, style: titleStyle),
                    const SizedBox(height: 4),
                    _rating(offer),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            children: [
              _info(Icons.schedule, '${offer.durationMin} min'),
              _info(
                Icons.signal_cellular_alt,
                context.tr(OfferLabels.levels[offer.level] ?? offer.level),
              ),
              _info(
                Icons.groups_outlined,
                offer.mode == OfferMode.both
                    ? context.tr('En personne ou en ligne')
                    : context.tr(OfferLabels.modes[offer.mode] ?? offer.mode),
              ),
              if (offer.location.isNotEmpty)
                _info(Icons.place_outlined, offer.location),
              _info(
                Icons.calendar_today_outlined,
                offer.availableDays
                    .map((day) => context.tr(OfferLabels.days[day] ?? day))
                    .join(' · '),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(context.tr('Description'), style: titleStyle),
        const SizedBox(height: 8),
        Text(offer.description),
      ],
    );
  }

  Widget _rating(OfferModel offer) {
    final style = Theme.of(context).textTheme.bodySmall;
    if (offer.ratingCount == 0) {
      return Text(context.tr('Pas encore de note'), style: style);
    }
    return Row(
      children: [
        const Icon(Icons.star_rounded, size: 18, color: AppColors.warning),
        const SizedBox(width: 4),
        Text(
          '${offer.ratingAvg.toStringAsFixed(1)} (${offer.ratingCount})',
          style: style,
        ),
      ],
    );
  }

  Widget _info(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _bookingBar(OfferModel offer) {
    final theme = Theme.of(context);
    final uid = context.watch<AuthProvider>().user?.uid;
    final isMine = offer.tutorId == uid;
    final label = isMine
        ? "C'est ton offre"
        : offer.isActive
        ? 'Réserver'
        : 'Offre désactivée';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Row(
          children: [
            Text(
              context.tr('{n} crédits', {'n': '${offer.price}'}),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: AppButton(
                label: context.tr(label),
                onPressed: isMine || !offer.isActive
                    ? null
                    : () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.booking, arguments: offer.id),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
