import 'package:campnest/app.dart';
import 'package:campnest/data/mock_seed.dart';
import 'package:campnest/domain/booking.dart';
import 'package:campnest/domain/packing.dart';
import 'package:campnest/domain/search.dart';
import 'package:campnest/domain/site.dart';
import 'package:campnest/domain/stay.dart';

import 'support/test_app.dart';

Campsite _site({
  Set<Amenity> amenities = const {Amenity.pets, Amenity.power},
  int open = 1,
  int close = 12,
  int minNights = 1,
}) => Campsite(
  id: 'c',
  name: 'C',
  region: 'Willow River',
  about: '',
  priceCents: 2000,
  amenities: amenities,
  host: '',
  policy: CancellationPolicy.moderate,
  x: 0,
  y: 0,
  openMonth: open,
  closeMonth: close,
  minNights: minNights,
);

/// 2026-05-11 is a Monday.
StayDates _stay(int day, int nights) =>
    StayDates(DateTime(2026, 5, day, 17), nights);

Booking _booking({StayDates? dates, int plot = 3, bool cancelled = false}) =>
    Booking(
      id: 'b',
      siteId: 'c',
      siteName: 'C',
      plot: Plot(plot),
      dates: dates ?? _stay(11, 2),
      guests: 2,
      paidCents: 10000,
      code: '1#',
      cancelled: cancelled,
    );

void main() {
  smokeTest(
    name: 'campnest',
    seed: mockSeed,
    app: (s) => CampNestApp(services: s),
  );

  group('price', () {
    int total(StayDraft d) => StayQuote.of(_site(), d).total;

    test('weekends, waterfront and plot types', () {
      expect(total(StayDraft(dates: _stay(11, 2), plot: const Plot(5))), 4000);
      expect(total(StayDraft(dates: _stay(11, 2), plot: const Plot(1))), 5000);
      expect(total(StayDraft(dates: _stay(15, 2), plot: const Plot(5))), 4800);
      expect(total(StayDraft(dates: _stay(11, 1), plot: const Plot(13))), 5200);
      final july = StayDates(DateTime(2026, 7, 6), 1);
      expect(total(StayDraft(dates: july, plot: const Plot(5))), 2300);
    });

    test('guests, pets, extras and the week discount', () {
      final quote = StayQuote.of(
        _site(),
        StayDraft(
          dates: _stay(11, 2),
          guests: 4,
          pets: 1,
          plot: const Plot(5),
          extras: const {Extra.firewood, Extra.breakfast},
        ),
      );
      expect(quote.guests, 1600);
      expect(quote.pets, 500);
      expect(quote.extras, 800 + 900 * 4 * 2);
      final week = StayQuote.of(
        _site(),
        StayDraft(dates: _stay(11, 7), plot: const Plot(5)),
      );
      expect(week.nights, 14800);
      expect(week.discount, 1480);
    });
  });

  group('availability', () {
    test('plots free up on the check-out day', () {
      final taken = [
        Occupancy(id: 'o', siteId: 'c', plot: 3, dates: _stay(10, 2)),
      ];
      expect(takenPlots(taken, 'c', _stay(11, 1)), {3});
      expect(takenPlots(taken, 'c', _stay(12, 1)), isEmpty);
      expect(takenPlots(taken, 'c', _stay(8, 2)), isEmpty);
      expect(takenPlots(taken, 'x', _stay(11, 1)), isEmpty);
    });

    test('season, minimum stay and length', () {
      final now = DateTime(2026, 5, 1, 15);
      String? check(StayDates d, {int close = 12, int min = 1}) =>
          datesProblem(_site(close: close, minNights: min), d, now);
      expect(check(_stay(1, 1)), isNull, reason: 'same day is fine');
      expect(check(StayDates(DateTime(2026, 4, 30), 1)), isNotNull);
      expect(check(_stay(30, 3), close: 5), contains('May'));
      expect(check(_stay(30, 2), close: 5), isNull);
      expect(check(_stay(11, 1), min: 2), contains('2 nights'));
      expect(check(_stay(11, 22)), isNotNull);
    });

    test('party must fit the plot and the rules', () {
      final draft = StayDraft(dates: _stay(11, 1), guests: 5);
      expect(
        partyProblem(_site(), draft.copyWith(plot: () => const Plot(9))),
        contains('4 guests'),
      );
      expect(
        partyProblem(_site(), draft.copyWith(plot: () => const Plot(5))),
        isNull,
      );
      expect(
        partyProblem(_site(amenities: {}), draft.copyWith(pets: 1)),
        contains('Pets'),
      );
    });

    test('next opening rolls into the following year', () {
      final site = _site(open: 5, close: 10);
      expect(site.nextOpen(DateTime(2026, 12, 3)), DateTime(2027, 5));
      expect(site.nextOpen(DateTime(2026, 2, 3)), DateTime(2026, 5));
      expect(site.nextOpen(DateTime(2026, 6, 3)), DateTime(2026, 6, 3));
    });

    test('search respects dates and plot type', () {
      final full = [
        for (final p in Plot.all)
          if (p.type == PlotType.cabin)
            Occupancy(
              id: '$p',
              siteId: 'c',
              plot: p.number,
              dates: _stay(11, 3),
            ),
      ];
      int count(SiteQuery q) =>
          q.apply([_site()], occupied: full, rating: (_) => 0).length;
      expect(count(SiteQuery(dates: _stay(12, 1))), 1);
      expect(count(SiteQuery(dates: _stay(12, 1), type: PlotType.cabin)), 0);
      expect(count(SiteQuery(dates: _stay(14, 1), type: PlotType.cabin)), 1);
      expect(count(const SiteQuery(maxCents: 1900)), 0);
    });
  });

  group('booking', () {
    test('phases include the check-out day', () {
      final b = _booking();
      expect(b.phase(DateTime(2026, 5, 10, 23)), BookingPhase.upcoming);
      expect(b.phase(DateTime(2026, 5, 13, 9)), BookingPhase.staying);
      expect(b.phase(DateTime(2026, 5, 14)), BookingPhase.past);
      expect(
        _booking(cancelled: true).phase(DateTime(2026, 5, 1)),
        BookingPhase.cancelled,
      );
    });

    test('refund follows the policy', () {
      final b = _booking();
      int refund(CancellationPolicy p, int day) =>
          b.refund(p, DateTime(2026, 5, day, 20));
      expect(refund(CancellationPolicy.moderate, 4), 10000);
      expect(refund(CancellationPolicy.moderate, 5), 5000);
      expect(refund(CancellationPolicy.moderate, 11), 0);
      expect(refund(CancellationPolicy.flexible, 10), 10000);
      expect(refund(CancellationPolicy.strict, 5), 0);
    });

    test('gate code is visible from two days before', () {
      final b = _booking();
      expect(b.codeVisible(DateTime(2026, 5, 8, 23)), isFalse);
      expect(b.codeVisible(DateTime(2026, 5, 9)), isTrue);
      expect(b.codeVisible(DateTime(2026, 5, 14)), isFalse);
    });

    test('a guest cannot be in two places', () {
      final b = _booking();
      expect(clashingBooking([b], _stay(12, 1)), b);
      expect(clashingBooking([b], _stay(13, 1)), isNull);
      expect(clashingBooking([b], _stay(12, 1), ignoreId: 'b'), isNull);
    });
  });

  test('packing list merges essentials and suggestions', () {
    var id = 0;
    final list = buildPackingList(_booking(), _site(amenities: {}), const [
      GearItem(id: '1', name: 'Power Bank', group: 'Safety'),
      GearItem(id: '2', name: 'Other trip', group: 'Fun', bookingId: 'z'),
    ], () => '${id++}');
    final names = list.map((g) => g.name).toList();
    expect(names, contains('Tent, poles and pegs'));
    expect(names, contains('Water, 5 L per person'));
    expect(names.where((n) => n.toLowerCase() == 'power bank'), hasLength(1));
    expect(names, isNot(contains('Other trip')));
    expect(list.every((g) => g.bookingId == 'b' && !g.packed), isTrue);
  });

  test('shopping list merges case-insensitively', () {
    Meal meal(List<String> items) => Meal(
      id: '$items',
      bookingId: 'b',
      day: 0,
      slot: MealSlot.dinner,
      name: '',
      ingredients: items,
    );
    expect(
      shoppingList([
        meal(['Rice', ' eggs ']),
        meal(['Eggs', '']),
      ]),
      [('eggs', 2), ('Rice', 1)],
    );
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'campnest',
      seed: mockSeed,
      app: (s) => CampNestApp(services: s),
    );
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('books a plot and gets a packing list', (tester) async {
    await launch(tester);
    await tester.enterText(find.byType(TextField), 'heron');
    await settle(tester);
    await tester.open(find.text('Heron Marsh'));
    await tester.open(find.text('Choose a plot'));
    for (final n in [5, 6, 7, 8]) {
      final plot = find.byKey(ValueKey('plot_$n'));
      await tester.open(plot);
      if (find.textContaining('Continue').evaluate().isNotEmpty) break;
    }
    await tester.open(find.textContaining('Continue'));
    await tester.open(find.textContaining('Firewood bundle'));
    await tester.open(find.textContaining('Book for'));
    expect(find.text('You are booked'), findsOneWidget);
    expect(find.textContaining('0 of '), findsOneWidget);
    await finish(tester);
  });

  testWidgets('cancels a stay with the policy refund', (tester) async {
    await launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Mirror Lake Camp'));
    await tester.open(find.text('Cancel booking'));
    expect(find.text('You get back'), findsOneWidget);
    await tester.open(find.widgetWithText(FilledButton, 'Cancel booking'));
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 2000));
    await settle(tester);
    expect(find.text('Cancelled'), findsOneWidget);
    await finish(tester);
  });
}
