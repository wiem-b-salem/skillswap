import '../../../core/models/model_constants.dart';

abstract final class BookingStateMachine {
  static const _allowed = <String, List<String>>{
    BookingStatus.pending: [
      BookingStatus.accepted,
      BookingStatus.refused,
      BookingStatus.cancelled,
    ],
    BookingStatus.accepted: [
      BookingStatus.completed,
      BookingStatus.cancelled,
    ],
    BookingStatus.refused: [],
    BookingStatus.cancelled: [],
    BookingStatus.completed: [],
  };

  static bool canTransition(String from, String to) {
    return _allowed[from]?.contains(to) ?? false;
  }

  static bool isFinal(String status) {
    return _allowed[status]?.isEmpty ?? true;
  }
}