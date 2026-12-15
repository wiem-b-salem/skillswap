import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/model_constants.dart';
import '../../../core/navigation/app_menu_button.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../widgets/status_chip.dart';

class MySessionsScreen extends StatelessWidget {
  const MySessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppMenuButton(),
          title: Text(context.tr('Mes séances')),
          bottom: TabBar(
            tabs: [
              Tab(text: context.tr("J'apprends")),
              Tab(text: context.tr("J'enseigne")),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _SessionList(asTutor: false),
            _SessionList(asTutor: true),
          ],
        ),
      ),
    );
  }
}

class _SessionList extends StatefulWidget {
  final bool asTutor;

  const _SessionList({required this.asTutor});

  @override
  State<_SessionList> createState() => _SessionListState();
}

class _SessionListState extends State<_SessionList>
    with AutomaticKeepAliveClientMixin {
  late Stream<List<BookingModel>> _bookings;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _bookings = _load();
  }

  Stream<List<BookingModel>> _load() {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return Stream.value(const []);
    final provider = context.read<BookingProvider>();
    return widget.asTutor
        ? provider.watchTutorBookings(uid)
        : provider.watchStudentBookings(uid);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return StreamBuilder<List<BookingModel>>(
      stream: _bookings,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('ERREUR MES SEANCES : ${snapshot.error}');
          return ErrorView(
            message: context.tr('Impossible de charger les séances.'),
            retryLabel: context.tr('Réessayer'),
            onRetry: () => setState(() => _bookings = _load()),
          );
        }
        final bookings = snapshot.data;
        if (bookings == null) return const LoadingIndicator();
        if (bookings.isEmpty) {
          return EmptyState(
            icon: Icons.event_note_outlined,
            title: context.tr('Aucune séance pour le moment'),
            message: context.tr(
              widget.asTutor
                  ? 'Les demandes des élèves apparaîtront ici.'
                  : 'Réserve une offre depuis Explorer pour commencer.',
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: bookings.length,
          itemBuilder: (context, i) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _card(context, bookings[i]),
          ),
        );
      },
    );
  }

  Widget _card(BuildContext context, BookingModel booking) {
    final theme = Theme.of(context);
    final isDimmed =
        booking.status == BookingStatus.refused ||
        booking.status == BookingStatus.cancelled;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 400),
      opacity: isDimmed ? 0.55 : 1,
      child: AppCard(
        onTap: () => Navigator.of(
          context,
        ).pushNamed(AppRoutes.sessionDetail, arguments: booking.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              booking.offerTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.asTutor
                  ? context.tr('Élève : {name}', {'name': booking.studentName})
                  : context.tr('Tuteur : {name}', {'name': booking.tutorName}),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusChip(status: booking.status),
                Text(
                  '${formatDay(context, booking.date)} · ${booking.slot}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
