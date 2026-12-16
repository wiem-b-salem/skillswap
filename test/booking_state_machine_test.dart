import 'package:flutter_test/flutter_test.dart';
import 'package:skillswap/core/models/model_constants.dart';
import 'package:skillswap/features/bookings/data/booking_state_machine.dart';

void main() {
  test('pending can become accepted, refused or cancelled', () {
    expect(BookingStateMachine.canTransition(
        BookingStatus.pending, BookingStatus.accepted), true);
    expect(BookingStateMachine.canTransition(
        BookingStatus.pending, BookingStatus.refused), true);
    expect(BookingStateMachine.canTransition(
        BookingStatus.pending, BookingStatus.cancelled), true);
  });

  test('pending cannot jump straight to completed', () {
    expect(BookingStateMachine.canTransition(
        BookingStatus.pending, BookingStatus.completed), false);
  });

  test('accepted can become completed or cancelled', () {
    expect(BookingStateMachine.canTransition(
        BookingStatus.accepted, BookingStatus.completed), true);
    expect(BookingStateMachine.canTransition(
        BookingStatus.accepted, BookingStatus.cancelled), true);
  });

  test('accepted cannot become refused', () {
    expect(BookingStateMachine.canTransition(
        BookingStatus.accepted, BookingStatus.refused), false);
  });

  test('final statuses cannot change', () {
    for (final s in [
      BookingStatus.refused,
      BookingStatus.cancelled,
      BookingStatus.completed,
    ]) {
      expect(BookingStateMachine.isFinal(s), true);
      expect(BookingStateMachine.canTransition(s, BookingStatus.pending), false);
    }
  });
}