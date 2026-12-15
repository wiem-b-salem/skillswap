import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/offer_model.dart';
import '../../../core/navigation/app_menu_button.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../../offers/data/offer_labels.dart';
import '../../offers/providers/offer_provider.dart';
import '../../offers/widgets/offer_card.dart';
import '../data/offer_filter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();
  late Stream<List<OfferModel>> _offers;
  String _query = '';
  String? _category;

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

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final firstName = (user?.displayName ?? '').split(' ').first;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppMenuButton(),
          title: Text(
            firstName.isEmpty
                ? context.tr('Accueil')
                : context.tr('Bonjour {name}', {'name': firstName}),
          ),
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
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _categoryChip(null, 'Toutes'),
                  for (final category in OfferLabels.categories)
                    _categoryChip(category, category),
                ],
              ),
            ),
            TabBar(
              tabs: [
                Tab(text: context.tr('Recommandés')),
                Tab(text: context.tr('Populaires')),
                Tab(text: context.tr('Nouveaux')),
              ],
            ),
            Expanded(
              child: StreamBuilder<List<OfferModel>>(
                stream: _offers,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    debugPrint('ERREUR ACCUEIL : ${snapshot.error}');
                    return ErrorView(
                      message: context.tr('Impossible de charger les offres.'),
                      retryLabel: context.tr('Réessayer'),
                      onRetry: _reload,
                    );
                  }
                  final all = snapshot.data;
                  if (all == null) return const LoadingIndicator();

                  final offers = OfferFilter(
                    query: _query,
                    category: _category,
                  ).apply(all);
                  return TabBarView(
                    children: [
                      _list(
                        OfferSorting.recommended(
                          offers,
                          uid: user?.uid,
                          credits: user?.credits ?? 0,
                        ),
                        user?.uid,
                      ),
                      _list(OfferSorting.popular(offers), user?.uid),
                      _list(OfferSorting.newest(offers), user?.uid),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryChip(String? value, String label) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(context.tr(label)),
        selected: _category == value,
        onSelected: (_) => setState(() => _category = value),
      ),
    );
  }

  Widget _list(List<OfferModel> offers, String? uid) {
    if (offers.isEmpty) {
      return SingleChildScrollView(
        child: EmptyState(
          icon: Icons.search_off,
          title: context.tr('Aucune offre trouvée'),
          message: context.tr('Essaie un autre mot ou une autre catégorie.'),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      itemCount: offers.length,
      itemBuilder: (context, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: OfferCard(offer: offers[i], isMine: offers[i].tutorId == uid),
      ),
    );
  }
}
