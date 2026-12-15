import 'package:flutter_test/flutter_test.dart';
import 'package:skillswap/core/models/model_constants.dart';
import 'package:skillswap/features/bookings/data/booking_slots.dart';

void main() {
  test('no available days gives no dates', () {
    expect(BookingSlots.upcomingDates([]), isEmpty);
  });

  test('all days gives 14 dates, starting tomorrow', () {
    final dates = BookingSlots.upcomingDates(WeekDays.all);
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);

    expect(dates.length, 14);
    expect(dates.first, tomorrow);
  });

  test('only returns the requested weekday', () {
    final dates = BookingSlots.upcomingDates(['mon']);

    expect(dates.length, 2);
    for (final d in dates) {
      expect(d.weekday, DateTime.monday);
    }
  });
}