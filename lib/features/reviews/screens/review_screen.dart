import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/model_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../../bookings/providers/booking_provider.dart';
import '../providers/review_provider.dart';

class ReviewScreen extends StatefulWidget {
  final String bookingId;

  const ReviewScreen({super.key, required this.bookingId});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentCtrl = TextEditingController();
  late Future<BookingModel?> _booking;
  int _rating = 0;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _booking = _load();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<BookingModel?> _load() =>
      context.read<BookingProvider>().getBooking(widget.bookingId);

  String? _validateComment(String? value) {
    if ((value ?? '').trim().length < 10) return '10 caractères minimum';
    return null;
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate() || _rating == 0) return;
    FocusScope.of(context).unfocus();

    final error = await context.read<ReviewProvider>().submit(
      bookingId: widget.bookingId,
      rating: _rating,
      comment: _commentCtrl.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr(error ?? 'Merci pour ton avis !')),
        backgroundColor: error == null
            ? null
            : Theme.of(context).colorScheme.error,
      ),
    );
    if (error == null) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().user?.uid;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Laisser un avis'))),
      body: FutureBuilder<BookingModel?>(
        future: _booking,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingIndicator();
          }
          if (snapshot.hasError) {
            debugPrint('ERREUR CHARGEMENT AVIS : ${snapshot.error}');
            return ErrorView(
              message: context.tr('Impossible de charger les séances.'),
              retryLabel: context.tr('Réessayer'),
              onRetry: () {
                final booking = _load();
                setState(() => _booking = booking);
              },
            );
          }
          final booking = snapshot.data;
          if (booking == null ||
              booking.studentId != uid ||
              booking.status != BookingStatus.completed ||
              booking.reviewed) {
            return EmptyState(
              icon: Icons.rate_review_outlined,
              title: context.tr('Tu ne peux pas évaluer cette séance.'),
            );
          }
          return _form(booking);
        },
      ),
    );
  }

  Widget _form(BookingModel booking) {
    final theme = Theme.of(context);
    final isSaving = context.watch<ReviewProvider>().isSaving;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              booking.offerTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              context.tr('Tuteur : {name}', {'name': booking.tutorName}),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            Center(
              child: RatingBar.builder(
                initialRating: _rating.toDouble(),
                minRating: 1,
                itemCount: 5,
                itemSize: 44,
                itemPadding: const EdgeInsets.symmetric(horizontal: 2),
                itemBuilder: (_, _) => const Icon(
                  Icons.star_rounded,
                  color: AppColors.warning,
                ),
                onRatingUpdate: (value) =>
                    setState(() => _rating = value.round()),
              ),
            ),
            if (_submitted && _rating == 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  context.tr('Choisis une note de 1 à 5 étoiles'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            const SizedBox(height: 28),
            AppTextField(
              controller: _commentCtrl,
              label: context.tr('Ton commentaire'),
              maxLines: 4,
              maxLength: 300,
              validator: _validateComment,
            ),
            const SizedBox(height: 20),
            AppButton(
              label: context.tr("Publier l'avis"),
              isLoading: isSaving,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
