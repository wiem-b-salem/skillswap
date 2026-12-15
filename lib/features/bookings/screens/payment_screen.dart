import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/booking_provider.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key, required this.draft});

  final BookingModel draft;

  Future<void> _confirm(BuildContext context) async {
    final booking = await context.read<BookingProvider>().createBooking(draft);
    if (!context.mounted || booking == null) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.confirmation,
      (route) => route.isFirst,
      arguments: booking.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BookingProvider>();
    final user = context.watch<AuthProvider>().user;
    final credits = user?.credits ?? 0;
    final enough = credits >= draft.price;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Paiement'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(draft.offerTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(context.tr('Tuteur : {name}', {'name': draft.tutorName})),
                const SizedBox(height: 4),
                Text('${formatDay(context, draft.date)} · ${draft.slot}'),
                if (draft.message.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(draft.message),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('Prix : {n} crédits', {'n': '${draft.price}'})),
                const SizedBox(height: 4),
                Text(context.tr('Ton solde : {n} crédits', {'n': '$credits'})),
                const SizedBox(height: 4),
                Text(
                  context.tr('Solde après : {n} crédits', {
                    'n': '${credits - draft.price}',
                  }),
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (!enough)
            Text(
              context.tr('Crédits insuffisants.'),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          if (provider.error != null)
            Text(
              context.tr(provider.error!),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          const SizedBox(height: 16),
          AppButton(
            label: context.tr('Confirmer'),
            isLoading: provider.isLoading,
            onPressed: enough ? () => _confirm(context) : null,
          ),
        ],
      ),
    );
  }
}
