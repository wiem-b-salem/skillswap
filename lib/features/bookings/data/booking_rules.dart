import '../../../core/models/booking_model.dart';
import '../../../core/models/model_constants.dart';

/// Changement de statut interdit (séance déjà annulée, terminée...).
class InvalidTransitionException implements Exception {
  const InvalidTransitionException();
}

/// Crédits à rendre ou à verser quand une séance change de statut.
class CreditMovement {
  final String userId;
  final String type;
  final int amount;

  const CreditMovement({
    required this.userId,
    required this.type,
    required this.amount,
  });

  static CreditMovement? forStatus(BookingModel booking, String status) {
    switch (status) {
      case BookingStatus.refused:
      case BookingStatus.cancelled:
        return CreditMovement(
          userId: booking.studentId,
          type: TransactionType.refund,
          amount: booking.price,
        );
      case BookingStatus.completed:
        return CreditMovement(
          userId: booking.tutorId,
          type: TransactionType.earn,
          amount: booking.price,
        );
      default:
        return null;
    }
  }
}

extension BookingTime on BookingModel {
  /// Début réel de la séance : [date] ne contient que le jour,
  /// l'heure est dans [slot] (par exemple « 14:00 »).
  DateTime get startsAt {
    final parts = slot.split(':');
    final hour = int.tryParse(parts.first) ?? 0;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  bool get isOpen =>
      status == BookingStatus.pending || status == BookingStatus.accepted;
}

/// Séances en cours d'abord (la plus proche en premier), puis l'historique.
List<BookingModel> sortBookings(List<BookingModel> bookings) {
  return [...bookings]..sort((a, b) {
    if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
    return a.isOpen
        ? a.startsAt.compareTo(b.startsAt)
        : b.startsAt.compareTo(a.startsAt);
  });
}
