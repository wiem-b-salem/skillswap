import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/offer_model.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/booking_slots.dart';
import '../providers/booking_provider.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.offer});

  final OfferModel offer;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _messageController = TextEditingController();
  DateTime? _date;
  String? _slot;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _continue() {
    final user = context.read<AuthProvider>().user!;
    final offer = widget.offer;

    final draft = BookingModel(
      id: '',
      offerId: offer.id,
      offerTitle: offer.title,
      tutorId: offer.tutorId,
      tutorName: offer.tutorName,
      studentId: user.uid,
      studentName: user.displayName,
      date: _date!,
      slot: _slot!,
      message: _messageController.text.trim(),
      price: offer.price,
      createdAt: DateTime.now(),
    );

    context.read<BookingProvider>().clearError();
    Navigator.pushNamed(context, AppRoutes.payment, arguments: draft);
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    final theme = Theme.of(context);
    final dates = BookingSlots.upcomingDates(offer.availableDays);
    final canContinue = _date != null && _slot != null;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Réserver une séance'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(offer.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('${offer.tutorName} · ${offer.durationMin} min'),
          const SizedBox(height: 24),
          Text(context.tr('Choisis une date'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (dates.isEmpty)
            Text(context.tr('Aucune date disponible pour cette offre.'))
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in dates)
                  ChoiceChip(
                    label: Text(formatDay(context, d)),
                    selected: _date == d,
                    onSelected: (_) => setState(() => _date = d),
                  ),
              ],
            ),
          const SizedBox(height: 24),
          Text(context.tr('Choisis un créneau'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in BookingSlots.times) _slotTile(t, theme),
            ],
          ),
          const SizedBox(height: 24),
          Text(context.tr('Message au tuteur (facultatif)'),
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _messageController,
            maxLines: 3,
            maxLength: 200,
            decoration: InputDecoration(
              hintText: context.tr('Explique ce dont tu as besoin'),
            ),
          ),
          const SizedBox(height: 16),
          Text(context.tr('Total : {n} crédits', {'n': '${offer.price}'}),
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          AppButton(
            label: context.tr('Continuer'),
            onPressed: canContinue ? _continue : null,
          ),
        ],
      ),
    );
  }

  Widget _slotTile(String time, ThemeData theme) {
    final selected = _slot == time;
    final scheme = theme.colorScheme;

    return GestureDetector(
      onTap: () => setState(() => _slot = time),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surface,
          border: Border.all(
            color: selected ? scheme.primary : scheme.outline,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          time,
          style: TextStyle(
            color: selected ? scheme.onPrimary : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}