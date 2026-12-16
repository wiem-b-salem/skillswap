import '../../../core/models/booking_model.dart';
import '../../../core/models/model_constants.dart';

enum BookingEventType {
  newRequest,
  accepted,
  refused,
  cancelledByTutor,
  cancelledByStudent,
  completed,
}

class BookingEvent {
  final BookingEventType type;
  final BookingModel booking;

  const BookingEvent(this.type, this.booking);
}

int _rank(String? status) => switch (status) {
  null => -1,
  BookingStatus.pending => 0,
  BookingStatus.accepted => 1,
  _ => 2,
};

/// Compare les séances reçues aux statuts déjà connus, met [known] à jour et
/// renvoie ce qui mérite une notification. Un statut ne revient jamais en
/// arrière : une ancienne copie venant du cache est donc ignorée.
List<BookingEvent> detectBookingEvents({
  required Map<String, String> known,
  required List<BookingModel> bookings,
  required bool asTutor,
}) {
  final events = <BookingEvent>[];
  for (final booking in bookings) {
    final before = known[booking.id];
    if (_rank(booking.status) <= _rank(before)) continue;
    known[booking.id] = booking.status;

    final BookingEventType? type;
    if (before == null) {
      type = asTutor && booking.status == BookingStatus.pending
          ? BookingEventType.newRequest
          : null;
    } else if (asTutor) {
      type = booking.status == BookingStatus.cancelled
          ? BookingEventType.cancelledByStudent
          : null;
    } else {
      type = switch (booking.status) {
        BookingStatus.accepted => BookingEventType.accepted,
        BookingStatus.refused => BookingEventType.refused,
        BookingStatus.cancelled => BookingEventType.cancelledByTutor,
        BookingStatus.completed => BookingEventType.completed,
        _ => null,
      };
    }
    if (type != null) events.add(BookingEvent(type, booking));
  }
  return events;
}

/// Identifiant de notification stable d'un lancement à l'autre (31 bits).
int notificationId(String key) {
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  return hash & 0x7fffffff;
}
