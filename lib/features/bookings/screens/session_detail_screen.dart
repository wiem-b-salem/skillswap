import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/model_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../widgets/meeting_info_dialog.dart';
import '../widgets/status_chip.dart';

class SessionDetailScreen extends StatefulWidget {
  final String bookingId;

  const SessionDetailScreen({super.key, required this.bookingId});

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  late Stream<BookingModel?> _booking;

  @override
  void initState() {
    super.initState();
    _booking = _load();
  }

  Stream<BookingModel?> _load() =>
      context.read<BookingProvider>().watchBooking(widget.bookingId);

  void _showResult(bool ok, String successMessage) {
    if (!mounted) return;
    final error = context.read<BookingProvider>().error;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr(
            ok
                ? successMessage
                : error ?? 'Une erreur est survenue. Réessaie.',
          ),
        ),
        backgroundColor: ok ? null : Theme.of(context).colorScheme.error,
      ),
    );
  }

  Future<void> _accept(BookingModel booking) async {
    final info = await showDialog<String>(
      context: context,
      builder: (context) => MeetingInfoDialog(
        title: context.tr('Accepter la demande ?'),
        actionLabel: context.tr('Accepter'),
        initial: booking.meetingInfo,
      ),
    );
    if (info == null || !mounted) return;
    final ok = await context.read<BookingProvider>().changeStatus(
      booking.id,
      BookingStatus.accepted,
      meetingInfo: info,
    );
    _showResult(ok, 'Séance acceptée');
  }

  Future<void> _editMeetingInfo(BookingModel booking) async {
    final info = await showDialog<String>(
      context: context,
      builder: (context) => MeetingInfoDialog(
        title: context.tr('Lieu de la séance'),
        actionLabel: context.tr('Enregistrer'),
        initial: booking.meetingInfo,
      ),
    );
    if (info == null || !mounted) return;
    final ok = await context.read<BookingProvider>().setMeetingInfo(
      booking.id,
      info,
    );
    _showResult(ok, 'Informations enregistrées');
  }

  Future<void> _confirmStatus(
    BookingModel booking,
    String status, {
    required String title,
    required String message,
    required String action,
    required String success,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr(title)),
        content: Text(context.tr(message, {'n': '${booking.price}'})),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.tr('Retour')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.tr(action)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final ok = await context.read<BookingProvider>().changeStatus(
      booking.id,
      status,
    );
    _showResult(ok, success);
  }

  Future<void> _refuse(BookingModel booking) => _confirmStatus(
    booking,
    BookingStatus.refused,
    title: 'Refuser la demande ?',
    message: "L'élève récupérera ses {n} crédits.",
    action: 'Refuser',
    success: 'Demande refusée',
  );

  Future<void> _cancel(BookingModel booking, bool isTutor) => _confirmStatus(
    booking,
    BookingStatus.cancelled,
    title: 'Annuler la séance ?',
    message: isTutor
        ? "L'élève récupérera ses {n} crédits."
        : 'Tu récupéreras tes {n} crédits.',
    action: 'Annuler la séance',
    success: 'Séance annulée',
  );

  Future<void> _complete(BookingModel booking) => _confirmStatus(
    booking,
    BookingStatus.completed,
    title: 'Marquer comme terminée ?',
    message: 'Tu recevras {n} crédits. Cette action est définitive.',
    action: 'Terminer',
    success: 'Séance terminée',
  );

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().user?.uid;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Détail de la séance'))),
      body: StreamBuilder<BookingModel?>(
        stream: _booking,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('ERREUR DETAIL SEANCE : ${snapshot.error}');
            return ErrorView(
              message: context.tr('Impossible de charger les séances.'),
              retryLabel: context.tr('Réessayer'),
              onRetry: () => setState(() => _booking = _load()),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator();
          }
          final booking = snapshot.data;
          if (booking == null) {
            return EmptyState(
              icon: Icons.event_busy_outlined,
              title: context.tr('Séance introuvable'),
            );
          }
          return _content(booking, isTutor: booking.tutorId == uid);
        },
      ),
    );
  }

  Widget _content(BookingModel booking, {required bool isTutor}) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StatusChip(status: booking.status),
        ),
        const SizedBox(height: 12),
        Text(
          booking.offerTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            children: [
              _info(
                Icons.person_outline,
                isTutor
                    ? context.tr('Élève : {name}', {
                        'name': booking.studentName,
                      })
                    : context.tr('Tuteur : {name}', {
                        'name': booking.tutorName,
                      }),
              ),
              _info(
                Icons.schedule,
                '${formatDay(context, booking.date)} · ${booking.slot}',
              ),
              _info(
                Icons.toll_outlined,
                context.tr('{n} crédits', {'n': '${booking.price}'}),
              ),
              if (booking.message.isNotEmpty)
                _info(Icons.chat_bubble_outline, booking.message),
            ],
          ),
        ),
        // Le lien ou le lieu apparaît en fondu dès que la séance est acceptée.
        AnimatedOpacity(
          duration: const Duration(milliseconds: 500),
          opacity: booking.status == BookingStatus.accepted ? 1 : 0,
          child: booking.status == BookingStatus.accepted
              ? Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: _meetingCard(booking, isTutor),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 28),
        ..._actions(booking, isTutor),
      ],
    );
  }

  Widget _meetingCard(BookingModel booking, bool isTutor) {
    return AppCard(
      child: Row(
        children: [
          Icon(
            Icons.place_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: booking.meetingInfo.isEmpty
                ? Text(context.tr("Le lieu ou le lien n'est pas encore indiqué."))
                : SelectableText(booking.meetingInfo),
          ),
          if (isTutor)
            IconButton(
              tooltip: context.tr('Modifier'),
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _editMeetingInfo(booking),
            ),
        ],
      ),
    );
  }

  List<Widget> _actions(BookingModel booking, bool isTutor) {
    final isLoading = context.watch<BookingProvider>().isLoading;
    final isPending = booking.status == BookingStatus.pending;
    final isAccepted = booking.status == BookingStatus.accepted;

    return [
      if (isTutor && isPending) ...[
        AppButton(
          label: context.tr('Accepter'),
          isLoading: isLoading,
          onPressed: () => _accept(booking),
        ),
        const SizedBox(height: 12),
        AppButton(
          label: context.tr('Refuser'),
          outlined: true,
          onPressed: isLoading ? null : () => _refuse(booking),
        ),
      ],
      if (isTutor && isAccepted) ...[
        AppButton(
          label: context.tr('Marquer comme terminée'),
          isLoading: isLoading,
          onPressed: () => _complete(booking),
        ),
        const SizedBox(height: 12),
      ],
      if (isAccepted || (!isTutor && isPending))
        AppButton(
          label: context.tr('Annuler la séance'),
          outlined: true,
          onPressed: isLoading ? null : () => _cancel(booking, isTutor),
        ),
      if (!isTutor &&
          booking.status == BookingStatus.completed &&
          !booking.reviewed)
        AppButton(
          label: context.tr('Laisser un avis'),
          icon: Icons.star_outline,
          onPressed: () => Navigator.of(
            context,
          ).pushNamed(AppRoutes.review, arguments: booking.id),
        ),
    ];
  }

  Widget _info(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
