import 'package:flutter_test/flutter_test.dart';
import 'package:skillswap/core/models/booking_model.dart';
import 'package:skillswap/core/models/model_constants.dart';
import 'package:skillswap/features/bookings/data/booking_repository.dart';
import 'package:skillswap/features/bookings/data/booking_rules.dart';
import 'package:skillswap/features/wallet/data/wallet_repository.dart';

BookingModel booking({
  String id = '',
  String status = BookingStatus.pending,
  int day = 20,
  String slot = '14:00',
}) => BookingModel(
  id: id,
  offerId: 'o1',
  offerTitle: 'Aide en Flutter',
  tutorId: 'tutor',
  tutorName: 'Tuteur',
  studentId: 'student',
  studentName: 'Élève',
  date: DateTime(2026, 12, day),
  slot: slot,
  price: 4,
  status: status,
  createdAt: DateTime(2026, 12, 1),
);

void main() {
  late MockWalletRepository wallet;
  late MockBookingRepository repo;

  Future<int> balance(String uid) => wallet.watchBalance(uid).first;

  setUp(() {
    wallet = MockWalletRepository(initialBalance: 10);
    repo = MockBookingRepository(wallet);
  });

  test("un refus rembourse l'élève", () async {
    final b = await repo.createBooking(booking());
    expect(await balance('student'), 6);

    await repo.changeStatus(b.id, BookingStatus.refused);

    expect(await balance('student'), 10);
    expect(await balance('tutor'), 10);
    final last = (await wallet.watchTransactions('student').first).first;
    expect(last.type, TransactionType.refund);
  });

  test('une séance terminée paie le tuteur', () async {
    final b = await repo.createBooking(booking());
    await repo.changeStatus(b.id, BookingStatus.accepted, meetingInfo: 'B12');
    expect((await repo.getBooking(b.id))!.meetingInfo, 'B12');

    await repo.changeStatus(b.id, BookingStatus.completed);

    expect(await balance('student'), 6);
    expect(await balance('tutor'), 14);
  });

  test('on ne peut pas être remboursé deux fois', () async {
    final b = await repo.createBooking(booking());
    await repo.changeStatus(b.id, BookingStatus.cancelled);

    await expectLater(
      repo.changeStatus(b.id, BookingStatus.cancelled),
      throwsA(isA<InvalidTransitionException>()),
    );
    expect(await balance('student'), 10);
  });

  test("l'heure de début vient du créneau", () {
    expect(booking(slot: '09:30').startsAt, DateTime(2026, 12, 20, 9, 30));
  });

  test("les séances en cours passent avant l'historique", () {
    final sorted = sortBookings([
      booking(id: 'fini', status: BookingStatus.completed, day: 10),
      booking(id: 'loin', day: 25),
      booking(id: 'proche', status: BookingStatus.accepted, day: 18),
    ]);

    expect(sorted.map((b) => b.id), ['proche', 'loin', 'fini']);
  });
}
