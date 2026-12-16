import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/model_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../bookings/data/booking_rules.dart';
import '../../bookings/providers/booking_provider.dart';
import '../data/booking_events.dart';
import 'notification_service.dart';

/// Écoute les séances de l'utilisatrice tant que l'application est ouverte :
/// affiche une notification à chaque changement et programme les rappels.
class BookingNotifier {
  BookingNotifier({
    required this.uid,
    required this.bookings,
    required this.l10n,
  });

  static const _reminderDelay = Duration(hours: 1);

  final String uid;
  final BookingProvider bookings;

  /// Traductions dans la langue choisie au moment de la notification.
  final AppLocalizations Function() l10n;

  final List<StreamSubscription<List<BookingModel>>> _subscriptions = [];
  final Map<String, DateTime> _reminders = {};
  Map<String, String> _known = {};
  bool _stopped = false;

  String get _storageKey => 'booking_statuses_$uid';

  Future<void> start() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_storageKey);
      if (saved != null) {
        _known = Map<String, String>.from(jsonDecode(saved) as Map);
      }
    } catch (e) {
      debugPrint('Statuts des séances illisibles : $e');
    }
    if (_stopped) return;
    bookings.clearOwnChanges();

    _listen(bookings.watchTutorBookings(uid), asTutor: true);
    _listen(bookings.watchStudentBookings(uid), asTutor: false);
  }

  /// À la déconnexion : plus d'écoute, ni de rappels pour ce compte.
  void stop() {
    _stopped = true;
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    for (final id in _reminders.keys) {
      _guard(NotificationService.instance.cancel(_reminderId(id)));
    }
  }

  void _listen(Stream<List<BookingModel>> stream, {required bool asTutor}) {
    _subscriptions.add(
      stream.listen(
        (list) => _onBookings(list, asTutor: asTutor),
        onError: (Object e) => debugPrint('ERREUR NOTIFICATIONS : $e'),
      ),
    );
  }

  void _onBookings(List<BookingModel> list, {required bool asTutor}) {
    final events = detectBookingEvents(
      known: _known,
      bookings: list,
      asTutor: asTutor,
    );
    for (final event in events) {
      final booking = event.booking;
      if (bookings.isOwnChange(booking.id, booking.status)) continue;
      _guard(_notify(event));
    }
    for (final booking in list) {
      _updateReminder(booking);
    }
    _guard(_save());
  }

  Future<void> _notify(BookingEvent event) {
    final booking = event.booking;
    final (title, body) = switch (event.type) {
      BookingEventType.newRequest => (
        'Nouvelle demande',
        '{student} souhaite réserver : {offer}',
      ),
      BookingEventType.accepted => (
        'Séance acceptée',
        '{tutor} a accepté ta demande : {offer}',
      ),
      BookingEventType.refused => (
        'Demande refusée',
        'Tes crédits te sont rendus : {offer}',
      ),
      BookingEventType.cancelledByTutor => (
        'Séance annulée',
        'Tes crédits te sont rendus : {offer}',
      ),
      BookingEventType.cancelledByStudent => (
        'Séance annulée',
        '{student} a annulé : {offer}',
      ),
      BookingEventType.completed => (
        'Séance terminée',
        'Donne ton avis sur : {offer}',
      ),
    };
    final texts = l10n();
    return NotificationService.instance.show(
      id: notificationId('${booking.id}_${booking.status}'),
      title: texts.tr(title),
      body: texts.tr(body, {
        'student': booking.studentName,
        'tutor': booking.tutorName,
        'offer': booking.offerTitle,
      }),
      route: AppRoutes.sessionDetail,
      argument: booking.id,
    );
  }

  int _reminderId(String bookingId) => notificationId('rappel_$bookingId');

  void _updateReminder(BookingModel booking) {
    if (booking.status != BookingStatus.accepted) {
      if (_reminders.remove(booking.id) != null ||
          booking.status != BookingStatus.pending) {
        _guard(NotificationService.instance.cancel(_reminderId(booking.id)));
      }
      return;
    }
    final when = booking.startsAt.subtract(_reminderDelay);
    if (when.isBefore(DateTime.now()) || _reminders[booking.id] == when) {
      return;
    }
    _reminders[booking.id] = when;
    final texts = l10n();
    _guard(
      NotificationService.instance.schedule(
        id: _reminderId(booking.id),
        title: texts.tr('Rappel de séance'),
        body: texts.tr('Ta séance commence dans une heure : {offer}', {
          'offer': booking.offerTitle,
        }),
        when: when,
        route: AppRoutes.sessionDetail,
        argument: booking.id,
      ),
    );
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_known));
  }

  // Une notification qui échoue ne doit jamais bloquer l'application.
  void _guard(Future<void> future) {
    unawaited(
      future.catchError((Object e) => debugPrint('ERREUR NOTIFICATION : $e')),
    );
  }
}
