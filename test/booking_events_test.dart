import 'package:flutter_test/flutter_test.dart';
import 'package:skillswap/core/models/booking_model.dart';
import 'package:skillswap/core/models/model_constants.dart';
import 'package:skillswap/features/notifications/data/booking_events.dart';
import 'package:skillswap/features/wallet/data/wallet_repository.dart';

BookingModel booking(String status) => BookingModel(
  id: 'b1',
  offerId: 'o1',
  offerTitle: 'Aide en Flutter',
  tutorId: 'tutor',
  tutorName: 'Tuteur',
  studentId: 'student',
  studentName: 'Élève',
  date: DateTime(2026, 12, 20),
  slot: '14:00',
  price: 4,
  status: status,
  createdAt: DateTime(2026, 12, 1),
);

void main() {
  List<BookingEventType> detect(
    Map<String, String> known,
    String status, {
    required bool asTutor,
  }) => detectBookingEvents(
    known: known,
    bookings: [booking(status)],
    asTutor: asTutor,
  ).map((e) => e.type).toList();

  test('le tuteur est prévenu une seule fois par demande', () {
    final known = <String, String>{};

    expect(detect(known, BookingStatus.pending, asTutor: true), [
      BookingEventType.newRequest,
    ]);
    expect(detect(known, BookingStatus.pending, asTutor: true), isEmpty);
  });

  test("l'élève est prévenu quand la séance est acceptée", () {
    final known = {'b1': BookingStatus.pending};

    expect(detect(known, BookingStatus.accepted, asTutor: false), [
      BookingEventType.accepted,
    ]);
  });

  test('une ancienne copie du cache ne déclenche rien', () {
    final known = {'b1': BookingStatus.accepted};

    expect(detect(known, BookingStatus.pending, asTutor: false), isEmpty);
    expect(detect(known, BookingStatus.accepted, asTutor: false), isEmpty);
  });

  test("l'élève n'est pas prévenu de sa propre réservation", () {
    expect(detect({}, BookingStatus.pending, asTutor: false), isEmpty);
  });

  test("l'identifiant de notification est stable et valide pour Android", () {
    final id = notificationId('rappel_abc');

    expect(id, notificationId('rappel_abc'));
    expect(id, isNot(notificationId('rappel_abd')));
    expect(id, inInclusiveRange(0, 0x7fffffff));
  });

  test('une recharge augmente le solde et crée une transaction', () async {
    final wallet = MockWalletRepository(initialBalance: 10);

    await wallet.topUp('student', 20);

    expect(await wallet.watchBalance('student').first, 30);
    final last = (await wallet.watchTransactions('student').first).single;
    expect(last.type, TransactionType.topup);
    expect(last.bookingId, isNull);
  });
}
