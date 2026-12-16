import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/model_constants.dart';
import '../../../core/models/offer_model.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/offer_provider.dart';

class MyOffersScreen extends StatefulWidget {
  const MyOffersScreen({super.key});

  @override
  State<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends State<MyOffersScreen> {
  late Stream<List<OfferModel>> _offers;

  @override
  void initState() {
    super.initState();
    _offers = _load();
  }

  Stream<List<OfferModel>> _load() {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return Stream.value(const []);
    return context.read<OfferProvider>().watchTutorOffers(uid);
  }

  void _create() => Navigator.of(context).pushNamed(AppRoutes.createOffer);

  Future<void> _toggle(OfferModel offer, bool isActive) async {
    final ok = await context.read<OfferProvider>().setActive(
      offer.id,
      isActive,
    );
    if (!mounted || ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('Une erreur est survenue. Réessaie.')),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthProvider>().user?.role;
    final isStudentOnly = role == UserRole.student;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Mes offres'))),
      floatingActionButton: isStudentOnly
          ? null
          : FloatingActionButton(
              onPressed: _create,
              tooltip: context.tr('Créer une offre'),
              child: const Icon(Icons.add),
            ),
      body: isStudentOnly
          ? EmptyState(
              icon: Icons.school_outlined,
              title: context.tr('Ton compte est en mode élève'),
              message: context.tr(
                'Choisis le rôle Tuteur ou Les deux dans ton profil pour publier des offres.',
              ),
              actionLabel: context.tr('Modifier le profil'),
              onAction: () =>
                  Navigator.of(context).pushNamed(AppRoutes.profileEdit),
            )
          : StreamBuilder<List<OfferModel>>(
              stream: _offers,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('ERREUR MES OFFRES : ${snapshot.error}');
                  return ErrorView(
                    message: context.tr('Impossible de charger les offres.'),
                    retryLabel: context.tr('Réessayer'),
                    onRetry: () => setState(() => _offers = _load()),
                  );
                }
                final offers = snapshot.data;
                if (offers == null) return const LoadingIndicator();
                if (offers.isEmpty) {
                  return EmptyState(
                    icon: Icons.local_offer_outlined,
                    title: context.tr('Aucune offre pour le moment'),
                    message: context.tr(
                      'Partage ce que tu maîtrises et gagne des crédits.',
                    ),
                    actionLabel: context.tr('Créer une offre'),
                    onAction: _create,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: offers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _offerCard(offers[i]),
                );
              },
            ),
    );
  }

  Widget _offerCard(OfferModel offer) {
    final theme = Theme.of(context);

    return AppCard(
      onTap: () => Navigator.of(
        context,
      ).pushNamed(AppRoutes.offerDetail, arguments: offer.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            offer.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${context.tr(offer.category)} · ${context.tr('{n} crédits', {'n': '${offer.price}'})}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Switch(
                value: offer.isActive,
                onChanged: (value) => _toggle(offer, value),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr(offer.isActive ? 'Active' : 'Désactivée'),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: context.tr("Modifier l'offre"),
                onPressed: () => Navigator.of(
                  context,
                ).pushNamed(AppRoutes.createOffer, arguments: offer),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
