import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/booking_provider.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key, required this.draft});

  final BookingModel draft;

  Future<void> _confirm(BuildContext context) async {
    final booking = await context.read<BookingProvider>().createBooking(draft);
    if (!context.mounted || booking == null) return;

    // TODO: replace with the confirmation screen (AppRoutes.confirmation,
    // argument: booking.id) once it exists.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demande envoyée au tuteur !')),
    );
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BookingProvider>();
    final user = context.watch<AuthProvider>().user;
    final credits = user?.credits ?? 0;
    final enough = credits >= draft.price;

    return Scaffold(
      appBar: AppBar(title: const Text('Paiement')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(draft.offerTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('Tuteur : ${draft.tutorName}'),
                const SizedBox(height: 4),
                Text(
                    'Date : ${DateFormat('EEE d MMM').format(draft.date)} à ${draft.slot}'),
                if (draft.message.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('Message : ${draft.message}'),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Prix : ${draft.price} crédits'),
                const SizedBox(height: 4),
                Text('Ton solde : $credits crédits'),
                const SizedBox(height: 4),
                Text(
                  'Solde après : ${credits - draft.price} crédits',
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (!enough)
            Text(
              'Crédits insuffisants.',
              style: TextStyle(color: theme.colorScheme.error),
            ),
          if (provider.error != null)
            Text(
              provider.error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Confirmer',
            isLoading: provider.isLoading,
            onPressed: enough ? () => _confirm(context) : null,
          ),
        ],
      ),
    );
  }
}