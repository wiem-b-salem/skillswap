import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/widgets.dart';
import '../../ads/services/interstitial_ad_service.dart';
import '../providers/booking_provider.dart';

class ConfirmationScreen extends StatefulWidget {
  final String bookingId;

  const ConfirmationScreen({super.key, required this.bookingId});

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  late final Future<BookingModel?> _booking;
  Timer? _adTimer;

  @override
  void initState() {
    super.initState();
    _booking = context.read<BookingProvider>().getBooking(widget.bookingId);
    // On laisse l'animation se terminer avant la publicité de test.
    _adTimer = Timer(
      const Duration(milliseconds: 2500),
      InterstitialAdService.instance.show,
    );
  }

  @override
  void dispose() {
    _adTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(context.tr('Confirmation')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Lottie.asset(
              'assets/lottie/success.json',
              width: 180,
              height: 180,
              repeat: false,
            ),
          ),
          Text(
            context.tr('Demande envoyée !'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr(
              'Le tuteur doit maintenant accepter ta demande. Si elle est refusée, tes crédits te sont rendus.',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FutureBuilder<BookingModel?>(
            future: _booking,
            builder: (context, snapshot) {
              final booking = snapshot.data;
              if (booking == null) return const SizedBox.shrink();
              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.offerTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('Tuteur : {name}', {
                        'name': booking.tutorName,
                      }),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatDay(context, booking.date)} · ${booking.slot}',
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 28),
          AppButton(
            label: context.tr('Voir ma séance'),
            onPressed: () => Navigator.of(context).pushReplacementNamed(
              AppRoutes.sessionDetail,
              arguments: widget.bookingId,
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: context.tr('Terminer'),
            outlined: true,
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ],
      ),
    );
  }
}
