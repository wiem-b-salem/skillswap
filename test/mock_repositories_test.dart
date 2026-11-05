import 'package:flutter_test/flutter_test.dart';
import 'package:skillswap/core/models/booking_model.dart';
import 'package:skillswap/features/bookings/data/booking_repository.dart';
import 'package:skillswap/features/wallet/data/wallet_repository.dart';

BookingModel draft(int price) => BookingModel(
      id: '',
      offerId: 'o1',
      offerTitle: 'Flutter help',
      tutorId: 't1',
      tutorName: 'Tutor',
      studentId: 's1',
      studentName: 'Student',
      date: DateTime(2026, 11, 10),
      slot: '14:00',
      price: price,
      createdAt: DateTime.now(),
    );

void main() {
  test('booking with enough credits debits the balance', () async {
    final wallet = MockWalletRepository(initialBalance: 10);
    final repo = MockBookingRepository(wallet);

    await repo.createBooking(draft(4));

    expect(await wallet.watchBalance('s1').first, 6);
    expect((await wallet.watchTransactions('s1').first).length, 1);
  });

  test('booking with too few credits throws', () async {
    final wallet = MockWalletRepository(initialBalance: 3);
    final repo = MockBookingRepository(wallet);

    expect(
      () => repo.createBooking(draft(5)),
      throwsA(isA<InsufficientCreditsException>()),
    );
  });
}