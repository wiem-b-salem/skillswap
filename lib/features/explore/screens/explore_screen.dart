import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/offer_model.dart';
import '../../../core/navigation/app_menu_button.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../../offers/providers/offer_provider.dart';
import '../../offers/widgets/offer_card.dart';
import '../data/offer_filter.dart';
import '../widgets/filter_sheet.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchCtrl = TextEditingController();
  late Stream<List<OfferModel>> _offers;
  OfferFilter _filter = const OfferFilter();

  @override
  void initState() {
    super.initState();
    _offers = context.read<OfferProvider>().watchActiveOffers();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _offers = context.read<OfferProvider>().watchActiveOffers();
    });
  }

  Future<void> _openFilters() async {
    FocusScope.of(context).unfocus();
    final result = await showModalBottomSheet<OfferFilter>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FilterSheet(initial: _filter),
    );
    if (result == null || !mounted) return;
    setState(() => _filter = result);
  }

  void _reset() {
    _searchCtrl.clear();
    setState(() => _filter = const OfferFilter());
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().user?.uid;

    return Scaffold(
      appBar: AppBar(
        leading: const AppMenuButton(),
        title: Text(context.tr('Explorer')),
        actions: [
          IconButton(
            tooltip: context.tr('Filtres'),
            onPressed: _openFilters,
            icon: Badge(
              isLabelVisible: _filter.activeCount > 0,
              label: Text('${_filter.activeCount}'),
              child: const Icon(Icons.tune),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: AppTextField(
              controller: _searchCtrl,
              label: context.tr('Rechercher une offre ou un tuteur'),
              prefixIcon: Icons.search,
              textInputAction: TextInputAction.search,
              onChanged: (value) =>
                  setState(() => _filter = _filter.withQuery(value)),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<OfferModel>>(
              stream: _offers,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('ERREUR EXPLORER : ${snapshot.error}');
                  return ErrorView(
                    message: context.tr('Impossible de charger les offres.'),
                    retryLabel: context.tr('Réessayer'),
                    onRetry: _reload,
                  );
                }
                final all = snapshot.data;
                if (all == null) return const LoadingIndicator();
                return _results(_filter.apply(all), uid);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _results(List<OfferModel> offers, String? uid) {
    if (offers.isEmpty) {
      return SingleChildScrollView(
        child: EmptyState(
          icon: Icons.search_off,
          title: context.tr('Aucune offre trouvée'),
          message: context.tr('Essaie un autre mot ou change les filtres.'),
          actionLabel: context.tr('Tout réinitialiser'),
          onAction: _reset,
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      itemCount: offers.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              context.tr('Résultats : {n}', {'n': '${offers.length}'}),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          );
        }
        final offer = offers[i - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: OfferCard(offer: offer, isMine: offer.tutorId == uid),
        );
      },
    );
  }
}
