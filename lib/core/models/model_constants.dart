abstract final class UserRole {
  static const student = 'student';
  static const tutor = 'tutor';
  static const both = 'both';
}

abstract final class OfferMode {
  static const inPerson = 'inPerson';
  static const meet = 'meet';
  static const both = 'both';
}

abstract final class OfferLevel {
  static const beginner = 'beginner';
  static const intermediate = 'intermediate';
  static const advanced = 'advanced';
}

abstract final class BookingStatus {
  static const pending = 'pending';
  static const accepted = 'accepted';
  static const refused = 'refused';
  static const cancelled = 'cancelled';
  static const completed = 'completed';
}

abstract final class TransactionType {
  static const welcome = 'welcome';
  static const topup = 'topup';
  static const spend = 'spend';
  static const refund = 'refund';
  static const earn = 'earn';
}

abstract final class WeekDays {
  static const all = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
}
