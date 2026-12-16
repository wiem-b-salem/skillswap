import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/offer_model.dart';
import '../../../core/widgets/widgets.dart';
import '../data/offer_lookup.dart';
import 'booking_screen.dart';

class BookingLoaderScreen extends StatefulWidget {
  const BookingLoaderScreen({super.key, required this.offerId});

  final String offerId;

  @override
  State<BookingLoaderScreen> createState() => _BookingLoaderScreenState();
}

class _BookingLoaderScreenState extends State<BookingLoaderScreen> {
  final OfferLookup _lookup = FirestoreOfferLookup();
  late Future<OfferModel?> _future;

  @override
  void initState() {
    super.initState();
    _future = _lookup.getOffer(widget.offerId);
  }

  void _retry() {
    setState(() => _future = _lookup.getOffer(widget.offerId));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<OfferModel?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: ErrorView(
              message: context.tr('Impossible de charger les offres.'),
              retryLabel: context.tr('Réessayer'),
              onRetry: _retry,
            ),
          );
        }
        final offer = snapshot.data;
        if (offer == null) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.search_off,
              title: context.tr('Offre introuvable'),
            ),
          );
        }
        return BookingScreen(offer: offer);
      },
    );
  }
}
