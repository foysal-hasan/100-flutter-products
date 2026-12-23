import 'package:clinicly/app.dart';
import 'package:clinicly/data/mock_seed.dart';
import 'package:clinicly/domain/appointment.dart';
import 'package:clinicly/domain/billing.dart';
import 'package:clinicly/domain/doctor.dart';
import 'package:clinicly/domain/doctor_query.dart';
import 'package:clinicly/domain/notices.dart';
import 'package:clinicly/domain/patient.dart';
import 'package:clinicly/domain/slot_finder.dart';

import 'support/test_app.dart';

void main() {
  smokeTest(
    name: 'clinicly',
    seed: mockSeed,
    app: (s) => CliniclyApp(services: s),
  );

  /// A Monday, 08:00.
  final now = DateTime(2026, 5, 4, 8);

  Doctor doctor({
    String id = 'd',
    double fee = 99.99,
    bool video = false,
    double rating = 4,
    int count = 1,
  }) => Doctor(
    id: id,
    name: 'Dr. $id',
    specialty: Specialty.general,
    clinicId: 'c',
    rating: rating,
    reviewCount: count,
    years: 5,
    fee: fee,
    bio: '',
    hours: const [WorkingBlock(1, 540, 660), WorkingBlock(2, 540, 600)],
    plans: const [InsurancePlan.bluepeak],
    offersVideo: video,
  );

  Appointment visit(
    DateTime start, {
    String id = 'a',
    String doctorId = 'd',
    String patientId = 'me',
    VisitType type = VisitType.consultation,
    bool cancelled = false,
    bool wantsEarlier = false,
  }) => Appointment(
    id: id,
    doctorId: doctorId,
    patientId: patientId,
    start: start,
    reason: 'x',
    type: type,
    isCancelled: cancelled,
    wantsEarlier: wantsEarlier,
  );

  SlotFinder finder({
    List<Appointment> visits = const [],
    List<BusyBlock> busy = const [],
  }) => SlotFinder(busy: busy, appointments: visits, now: now);

  List<String> times(
    SlotFinder f, {
    VisitType type = VisitType.consultation,
    String patientId = 'me',
    Appointment? moving,
    DateTime? day,
  }) => f
      .slots(
        doctor(),
        day ?? now,
        type: type,
        patientId: patientId,
        moving: moving,
      )
      .map(Fmt.time)
      .toList();

  group('slots', () {
    test('respect working hours, notice and duration', () {
      expect(times(finder()), ['10:00', '10:30']);
      expect(times(finder(), type: VisitType.extended), ['10:00']);
      expect(times(finder(), day: DateTime(2026, 5, 6)), isEmpty);
      expect(
        times(finder(), type: VisitType.followUp, day: DateTime(2026, 5, 5)),
        ['09:00', '09:15', '09:30', '09:45'],
      );
    });

    test('are blocked by overlap, not only by equal start times', () {
      final busy = [
        BusyBlock(
          id: 'b',
          doctorId: 'd',
          start: DateTime(2026, 5, 4, 10, 15),
          minutes: 15,
        ),
      ];
      expect(times(finder(busy: busy)), ['10:30']);
    });

    test('a patient cannot be booked with two doctors at once', () {
      final elsewhere = visit(DateTime(2026, 5, 4, 10), doctorId: 'other');
      expect(times(finder(visits: [elsewhere])), ['10:30']);
      expect(times(finder(visits: [elsewhere]), patientId: 'kid'), [
        '10:00',
        '10:30',
      ]);
    });

    test('cancelled and moving visits release their time', () {
      final v = visit(DateTime(2026, 5, 4, 10));
      expect(times(finder(visits: [v])), ['10:30']);
      expect(times(finder(visits: [v]), moving: v), ['10:00', '10:30']);
      expect(times(finder(visits: [v.copyWith(isCancelled: true)])), [
        '10:00',
        '10:30',
      ]);
    });

    test('an earlier time is found only before the visit', () {
      final v = visit(DateTime(2026, 5, 5, 9));
      expect(
        finder(visits: [v]).earlierThan(v, doctor()),
        DateTime(2026, 5, 4, 10),
      );
      final first = visit(DateTime(2026, 5, 4, 10));
      expect(finder(visits: [first]).earlierThan(first, doctor()), isNull);
    });
  });

  group('money', () {
    test('insurance pays only at doctors who accept the plan', () {
      final covered = estimateCost(
        doctor(),
        VisitType.consultation,
        InsurancePlan.bluepeak,
      );
      expect(covered.covered, 79.99);
      expect(covered.due, 20);
      expect(
        estimateCost(
          doctor(),
          VisitType.consultation,
          InsurancePlan.unity,
        ).covered,
        0,
      );
    });

    test('late cancellation costs half, 24 hours ahead is free', () {
      expect(
        cancellationFee(
          visit(now.add(const Duration(hours: 24))),
          doctor(),
          now,
        ),
        0,
      );
      expect(
        cancellationFee(
          visit(now.add(const Duration(hours: 23, minutes: 59))),
          doctor(fee: 60),
          now,
        ),
        30,
      );
    });

    test('bills become overdue the day after 30 days', () {
      final bill = Bill(
        id: 'b',
        appointmentId: 'a',
        title: '',
        total: 10,
        covered: 2.5,
        issuedAt: DateTime(2026, 4, 4, 15),
      );
      expect(bill.statusAt(DateTime(2026, 5, 4, 23)), BillStatus.due);
      expect(bill.statusAt(DateTime(2026, 5, 5)), BillStatus.overdue);
      expect(outstanding([bill, bill.paid(now, 'Card')]), 7.5);
    });
  });

  group('visit windows', () {
    test('check-in and moving follow the clock', () {
      final v = visit(now.add(const Duration(hours: 72)));
      expect(v.canCheckIn(now), isTrue);
      expect(v.canCheckIn(now.subtract(const Duration(minutes: 1))), isFalse);
      expect(v.copyWith(intake: '').canCheckIn(now), isFalse);
      final soon = visit(now.add(const Duration(hours: 3)));
      expect(soon.canReschedule(now), isFalse);
      expect(soon.canCancel(now), isTrue);
    });

    test('a visit completes at its end, not its start', () {
      final v = visit(now.subtract(const Duration(minutes: 20)));
      expect(v.statusAt(now), VisitStatus.upcoming);
      expect(
        v.statusAt(now.add(const Duration(minutes: 10))),
        VisitStatus.completed,
      );
    });
  });

  test('own reviews move the average', () {
    final own = Review(
      id: 'r',
      doctorId: 'd',
      author: 'A',
      rating: 5,
      text: '',
      at: now,
      appointmentId: 'a',
    );
    final result = ratingOf(doctor(), [own]);
    expect(result.count, 2);
    expect(result.rating, 4.5);
  });

  test('age turns on the birthday', () {
    final patient = Patient(
      id: 'p',
      name: 'P',
      relation: '',
      birthDate: DateTime(2000, 5, 5),
    );
    expect(patient.ageOn(DateTime(2026, 5, 4)), 25);
    expect(patient.ageOn(DateTime(2026, 5, 5)), 26);
  });

  test('query filters by price, video and availability', () {
    final doctors = [
      doctor(id: 'a', fee: 50),
      doctor(id: 'b', fee: 150, video: true),
    ];
    List<String> run(DoctorQuery query) => query
        .apply(
          doctors: doctors,
          clinicOf: (_) => 'Clinic',
          nextSlotOf: (d) =>
              d.id == 'a' ? now.add(const Duration(days: 5)) : now,
          ratingOf: (d) => d.rating,
          plan: InsurancePlan.unity,
          now: now,
        )
        .map((d) => d.id)
        .toList();
    expect(run(const DoctorQuery()), ['b', 'a']);
    expect(run(const DoctorQuery(sort: DoctorSort.price)), ['a', 'b']);
    expect(run(const DoctorQuery(maxFee: 60)), ['a']);
    expect(run(const DoctorQuery(withinDays: 3)), ['b']);
    expect(run(const DoctorQuery(onlyInsured: true)), isEmpty);
  });

  test('notices announce an earlier time only when asked', () {
    List<NoticeKind> kinds({required bool wants}) {
      final v = visit(DateTime(2026, 5, 12, 9), wantsEarlier: wants);
      return buildNotices(
        appointments: [v],
        doctors: [doctor()],
        bills: const [],
        records: const [],
        reviews: const [],
        finder: finder(visits: [v]),
        reminderHours: 48,
      ).map((n) => n.kind).toList();
    }

    expect(kinds(wants: true), [NoticeKind.earlier]);
    expect(kinds(wants: false), isEmpty);
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'clinicly',
    seed: mockSeed,
    app: (s) => CliniclyApp(services: s),
  );

  Future<void> shutDown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  testWidgets('books a visit from search to confirmation', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Find'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).hitTestable(), 'Lindqvist');
    await settle(tester);
    await tester.tap(find.text('Dr. Amara Lindqvist').hitTestable());
    await settle(tester);
    await tester.tap(find.textContaining('Book a visit'));
    await settle(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await settle(tester);
    await tester.open(
      find.descendant(
        of: find.byType(ChoiceChip),
        matching: find.textContaining(RegExp(r'^\d\d:\d\d$')),
      ),
    );
    await tester.tap(find.textContaining(RegExp('^Book ')).last);
    await settle(tester);
    expect(find.text('You are booked'), findsOneWidget);
    final cubit = tester
        .element(find.text('You are booked'))
        .read<CollectionCubit<Appointment>>();
    expect(cubit.items, hasLength(13));
    await shutDown(tester);
  });

  testWidgets('cancelling releases the visit and shows it as cancelled', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Visits'));
    await settle(tester);
    await tester.tap(find.text('Dr. Selin Arcadia').hitTestable());
    await settle(tester);
    await tester.open(find.widgetWithText(OutlinedButton, 'Cancel'));
    expect(find.textContaining('free of charge'), findsWidgets);
    await tester.tap(find.text('Cancel visit'));
    await settle(tester);
    final cubit = tester
        .element(find.byType(AppShell, skipOffstage: false))
        .read<CollectionCubit<Appointment>>();
    expect(cubit.byId('visit2')!.isCancelled, isTrue);
    await shutDown(tester);
  });

  testWidgets('paying a bill clears it', (tester) async {
    await launch(tester);
    await tester.open(find.text('to pay'));
    await tester.tap(find.text('Consultation, Dr. Valcourt'));
    await settle(tester);
    await tester.tap(find.text(r'Pay $19.00'));
    await settle(tester);
    final cubit = tester
        .element(find.text('Bills'))
        .read<CollectionCubit<Bill>>();
    expect(cubit.byId('bill1')!.paidAt, isNotNull);
    await shutDown(tester);
  });
}
