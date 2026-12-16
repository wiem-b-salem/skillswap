import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/offer_model.dart';
import '../../../core/models/review_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../../offers/providers/offer_provider.dart';
import '../../offers/widgets/offer_card.dart';
import '../providers/review_provider.dart';
import '../widgets/review_card.dart';

class TutorProfileScreen extends StatefulWidget {
  final String tutorId;

  const TutorProfileScreen({super.key, required this.tutorId});

  @override
  State<TutorProfileScreen> createState() => _TutorProfileScreenState();
}

class _TutorProfileScreenState extends State<TutorProfileScreen> {
  late Stream<UserModel?> _tutor;
  late Stream<List<OfferModel>> _offers;
  late Stream<List<ReviewModel>> _reviews;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final reviews = context.read<ReviewProvider>();
    _tutor = reviews.watchTutor(widget.tutorId);
    _reviews = reviews.watchTutorReviews(widget.tutorId);
    _offers = context.read<OfferProvider>().watchTutorOffers(widget.tutorId);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: Text(context.tr('Profil du tuteur'))),
        body: StreamBuilder<UserModel?>(
          stream: _tutor,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              debugPrint('ERREUR PROFIL TUTEUR : ${snapshot.error}');
              return _error('Impossible de charger le profil.');
            }
            final tutor = snapshot.data;
            final isLoading =
                snapshot.connectionState == ConnectionState.waiting;
            if (tutor == null && !isLoading) {
              return EmptyState(
                icon: Icons.person_off_outlined,
                title: context.tr('Tuteur introuvable'),
              );
            }
            // L'en-tête s'affiche tout de suite, même pendant le chargement :
            // l'animation Hero a besoin de l'avatar dès l'ouverture.
            return Column(
              children: [
                _header(tutor),
                TabBar(
                  tabs: [
                    Tab(text: context.tr('À propos')),
                    Tab(text: context.tr('Avis')),
                  ],
                ),
                Expanded(
                  child: tutor == null
                      ? const LoadingIndicator()
                      : TabBarView(children: [_about(tutor), _reviewList()]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _error(String message) {
    return ErrorView(
      message: context.tr(message),
      retryLabel: context.tr('Réessayer'),
      onRetry: () => setState(_load),
    );
  }

  Widget _header(UserModel? tutor) {
    final theme = Theme.of(context);
    final name = tutor?.displayName ?? '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Row(
        children: [
          Hero(
            tag: 'tutor-${widget.tutorId}',
            // Pendant l'animation, on garde l'avatar de l'écran précédent.
            flightShuttleBuilder: (_, _, direction, from, to) {
              final hero = direction == HeroFlightDirection.push ? from : to;
              return (hero.widget as Hero).child;
            },
            child: CircleAvatar(
              radius: 40,
              backgroundColor: theme.colorScheme.primary,
              child: Text(
                name.isEmpty ? '' : name.substring(0, 1).toUpperCase(),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                if (tutor != null) _rating(tutor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rating(UserModel tutor) {
    if (tutor.ratingCount == 0) return Text(context.tr('Pas encore de note'));
    return Row(
      children: [
        const Icon(Icons.star_rounded, size: 20, color: AppColors.warning),
        const SizedBox(width: 4),
        Text('${tutor.ratingAvg.toStringAsFixed(1)} (${tutor.ratingCount})'),
      ],
    );
  }

  Widget _about(UserModel tutor) {
    final titleStyle = Theme.of(
      context,
    ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(context.tr('Bio'), style: titleStyle),
        const SizedBox(height: 6),
        Text(
          tutor.bio.isEmpty
              ? context.tr('Aucune bio pour le moment.')
              : tutor.bio,
        ),
        const SizedBox(height: 20),
        Text(context.tr('Compétences'), style: titleStyle),
        const SizedBox(height: 8),
        if (tutor.skills.isEmpty)
          Text(context.tr('Aucune compétence ajoutée.'))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final skill in tutor.skills) Chip(label: Text(skill)),
            ],
          ),
        const SizedBox(height: 20),
        Text(context.tr('Ses offres'), style: titleStyle),
        const SizedBox(height: 8),
        _offerList(),
      ],
    );
  }

  Widget _offerList() {
    final uid = context.watch<AuthProvider>().user?.uid;

    return StreamBuilder<List<OfferModel>>(
      stream: _offers,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(context.tr('Impossible de charger les offres.'));
        }
        final offers = snapshot.data?.where((o) => o.isActive).toList();
        if (offers == null) return const LoadingIndicator();
        if (offers.isEmpty) {
          return Text(context.tr('Aucune offre pour le moment'));
        }
        return Column(
          children: [
            for (final offer in offers)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OfferCard(offer: offer, isMine: offer.tutorId == uid),
              ),
          ],
        );
      },
    );
  }

  Widget _reviewList() {
    return StreamBuilder<List<ReviewModel>>(
      stream: _reviews,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('ERREUR LISTE AVIS : ${snapshot.error}');
          return _error('Impossible de charger les avis.');
        }
        final reviews = snapshot.data;
        if (reviews == null) return const LoadingIndicator();
        if (reviews.isEmpty) {
          return SingleChildScrollView(
            child: EmptyState(
              icon: Icons.reviews_outlined,
              title: context.tr('Aucun avis pour le moment'),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reviews.length,
          itemBuilder: (context, i) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ReviewCard(review: reviews[i]),
          ),
        );
      },
    );
  }
}
