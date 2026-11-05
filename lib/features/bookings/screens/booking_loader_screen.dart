import 'package:flutter/material.dart';

import '../../../core/models/offer_model.dart';
import '../data/offer_lookup.dart';
import 'booking_screen.dart';

class BookingLoaderScreen extends StatefulWidget {
  const BookingLoaderScreen({super.key, required this.offerId});

  final String offerId;

  @override
  State<BookingLoaderScreen> createState() => _BookingLoaderScreenState();
}

class _BookingLoaderScreenState extends State<BookingLoaderScreen> {
  // Switch to FirestoreOfferLookup() once Eya's offers exist in Firestore.
  final OfferLookup _lookup = MockOfferLookup();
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
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Impossible de charger l\'offre.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _retry,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          );
        }
        final offer = snapshot.data;
        if (offer == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Offre introuvable.')),
          );
        }
        return BookingScreen(offer: offer);
      },
    );
  }
}