import '../../../core/models/model_constants.dart';

abstract final class BookingSlots {
  static const times = [
    '09:00',
    '10:00',
    '11:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
  ];

  /// Dates in the next [horizonDays] days (starting tomorrow) that fall on
  /// one of the tutor's available days, e.g. ['mon', 'wed'].
  static List<DateTime> upcomingDates(
    List<String> availableDays, {
    int horizonDays = 14,
  }) {
    final now = DateTime.now();
    final result = <DateTime>[];
    for (var i = 1; i <= horizonDays; i++) {
      final day = DateTime(now.year, now.month, now.day + i);
      final name = WeekDays.all[day.weekday - 1]; // weekday: 1 = Monday
      if (availableDays.contains(name)) result.add(day);
    }
    return result;
  }
}