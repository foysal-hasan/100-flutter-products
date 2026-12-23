import 'package:starchart/app.dart';
import 'package:starchart/data/mock_seed.dart';
import 'package:starchart/domain/astronomy.dart';
import 'package:starchart/domain/orbits.dart';
import 'package:starchart/domain/constellation.dart';
import 'package:starchart/domain/events.dart';
import 'package:starchart/domain/moon_phase.dart';
import 'package:starchart/domain/night.dart';
import 'package:starchart/domain/planet.dart';
import 'package:starchart/domain/site.dart';

import 'support/test_app.dart';

const _london = Site(
  id: 'london',
  name: 'London',
  latitude: 51.507,
  longitude: -0.128,
  utcOffsetMinutes: 0,
);

const _tromso = Site(
  id: 'tromso',
  name: 'Tromso',
  latitude: 69.65,
  longitude: 18.96,
  utcOffsetMinutes: 60,
);

Star _star(String name, double ra, double dec) =>
    Star(name: name, constellation: 'C', ra: ra, dec: dec, magnitude: 2);

Matcher _near(DateTime expected, Duration tolerance) => predicate<DateTime?>(
  (t) => t != null && t.difference(expected).abs() <= tolerance,
  'within $tolerance of $expected',
);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'starchart',
    seed: mockSeed,
    app: (s) => StarchartApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  smokeTest(
    name: 'starchart',
    seed: mockSeed,
    app: (s) => StarchartApp(services: s),
  );

  group('Moon', () {
    test('phase matches known lunar events', () {
      expect(MoonPhase(DateTime.utc(2024, 1, 25, 18)).name, 'Full Moon');
      expect(MoonPhase(DateTime.utc(2024, 4, 8, 18)).name, 'New Moon');
      expect(
        MoonPhase(DateTime.utc(2024, 1, 25, 18)).illumination,
        greaterThan(0.99),
      );
    });

    test('next full and new moon are right to about an hour', () {
      final phase = MoonPhase(DateTime.utc(2024, 1, 15));
      const tolerance = Duration(minutes: 90);
      expect(
        phase.nextFull,
        _near(DateTime.utc(2024, 1, 25, 17, 54), tolerance),
      );
      expect(phase.nextNew, _near(DateTime.utc(2024, 2, 9, 22, 59), tolerance));
    });

    test('distance stays between perigee and apogee', () {
      for (var d = 0; d < 60; d++) {
        final km = moonPosition(DateTime.utc(2026, 1, 1 + d)).distance;
        expect(km, inInclusiveRange(355000, 408000));
      }
    });
  });

  group('positions', () {
    test('Polaris stands at the latitude of the observer', () {
      final place = _london.look((
        ra: 37.95,
        dec: 89.264,
        distance: 0,
      ), DateTime.utc(2026, 5, 5, 22));
      expect(place.altitude, closeTo(51.5, 0.8));
      final fromNorth = place.azimuth > 180
          ? 360 - place.azimuth
          : place.azimuth;
      expect(fromNorth, lessThan(1.5));
    });

    test('the centre of the galaxy lies in Sagittarius', () {
      final center = milkyWayAt(0);
      expect(center.ra, closeTo(266.4, 0.1));
      expect(center.dec, closeTo(-28.9, 0.1));
    });

    test('Jupiter met Saturn on 21 December 2020', () {
      final time = DateTime.utc(2020, 12, 21, 18);
      expect(
        separation(
          planetPosition('jupiter', time),
          planetPosition('saturn', time),
        ),
        lessThan(0.3),
      );
    });

    test('Venus crossed the Sun on 6 June 2012', () {
      final time = DateTime.utc(2012, 6, 6, 1, 30);
      expect(
        separation(planetPosition('venus', time), sunPosition(time)),
        lessThan(0.4),
      );
    });

    test('magnitudes are realistic', () {
      final time = DateTime.utc(2026, 1, 10);
      expect(planetMagnitude('jupiter', time), closeTo(-2.7, 0.3));
      expect(planetMagnitude('venus', time), lessThan(-3.5));
      expect(planetMagnitude('neptune', time), closeTo(7.8, 0.3));
    });
  });

  group('night', () {
    test('sunset and sunrise match London at midsummer', () {
      final night = Night.at(_london, DateTime.utc(2024, 6, 20, 15));
      const tolerance = Duration(minutes: 3);
      expect(night.sunset, _near(DateTime.utc(2024, 6, 20, 20, 21), tolerance));
      expect(night.sunrise, _near(DateTime.utc(2024, 6, 21, 3, 43), tolerance));
    });

    test('after midnight the running night is used until sunrise', () {
      final late = Night.at(_london, DateTime.utc(2026, 1, 10, 2));
      expect(late.start, DateTime.utc(2026, 1, 9, 12));
      final morning = Night.at(_london, DateTime.utc(2026, 1, 10, 10));
      expect(morning.start, DateTime.utc(2026, 1, 10, 12));
    });

    test('the midnight sun gives no darkness', () {
      final night = Night.at(_tromso, DateTime.utc(2026, 6, 21, 12));
      expect(night.sunset, isNull);
      expect(night.darkStart, isNull);
      expect(night.passage(_star('Vega', 279.24, 38.78)).isVisible, isFalse);
    });

    test('stars are sorted into circumpolar, rising and never visible', () {
      final night = Night.at(_london, DateTime.utc(2026, 1, 10, 20));
      expect(night.passage(_star('Dubhe', 165.9, 61.75)).isAlwaysUp, isTrue);
      expect(night.passage(_star('Acrux', 186.6, -63.1)).neverRises, isTrue);
      final sirius = night.passage(_star('Sirius', 101.28, -16.72));
      expect(sirius.isVisible, isTrue);
      expect(sirius.bestAltitude, closeTo(90 - 51.5 - 16.7, 0.5));
      expect(sirius.rise!.isBefore(sirius.best!), isTrue);
    });
  });

  group('events', () {
    final events = upcomingEvents(
      DateTime.utc(2025, 12, 25),
      showers: const [
        MeteorShower(
          id: 'quad',
          name: 'Quadrantids',
          peakMonth: 1,
          peakDay: 3,
          rate: 80,
          parent: '',
          ra: 230,
          dec: 49,
          note: '',
        ),
      ],
      eclipses: const [],
    );
    SkyEvent byTitle(String title) =>
        events.firstWhere((e) => e.title == title);

    test('are sorted and cross the new year', () {
      expect(events, [...events]..sort((a, b) => a.at.compareTo(b.at)));
      expect(byTitle('Quadrantids peak').at.year, 2026);
      expect(byTitle('Quadrantids peak').body, contains('Bright moonlight'));
    });

    test('find oppositions and equinoxes', () {
      const day = Duration(days: 1, hours: 12);
      expect(
        byTitle('Jupiter at opposition').at,
        _near(DateTime.utc(2026, 1, 10), day),
      );
      expect(
        byTitle('March equinox').at,
        _near(DateTime.utc(2026, 3, 20, 14, 46), const Duration(hours: 1)),
      );
    });

    test('expected meteors fall with altitude and light', () {
      int count(double altitude, double limit) => expectedMeteors(
        idealRate: 100,
        radiantAltitude: altitude,
        limitingMagnitude: limit,
      );
      expect(count(90, 6.5), 100);
      expect(count(30, 6.5), 50);
      expect(count(90, 5.5), 45);
      expect(count(90, 4), lessThan(20));
      expect(count(0, 6.5), 0);
    });
  });

  test('star hit testing picks the nearest star within reach', () {
    final sky = Constellation(
      id: 'c',
      name: 'C',
      meaning: '',
      season: '',
      story: '',
      tip: '',
      stars: [_star('A', 10, 0), _star('B', 20, 0)],
      lines: const [],
    );
    final a = sky.chart.first;
    final b = sky.chart.last;
    expect(a.x, greaterThan(b.x), reason: 'east is on the left');
    expect(sky.starAt(b.x + 0.02, b.y)?.name, 'B');
    expect(sky.starAt(0.5, 0.95), isNull);
  });

  test('planetary birthdays repeat every local year', () {
    const mars = Planet(
      id: 'mars',
      name: 'Mars',
      tagline: '',
      color: 0,
      bandColor: 0,
      hasRings: false,
      isBanded: false,
      gravity: 3.71,
      distanceAu: 1.52,
      diameterKm: 6792,
      dayHours: 24.7,
      yearDays: 687,
      moons: 2,
      temperature: -65,
      tilt: 25,
      escapeVelocity: 5,
      facts: [],
      howToSee: '',
    );
    final birth = DateTime.utc(2000);
    final now = DateTime.utc(2000).add(const Duration(days: 700));
    expect(mars.ageOf(birth, now), closeTo(1.02, 0.01));
    expect(
      mars.nextBirthday(birth, now),
      birth.add(const Duration(days: 687 * 2)),
    );
  });

  testWidgets('a planned object is logged and leaves the plan', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.enterText(find.byType(TextField), 'whirlpool');
    await settle(tester);
    await tester.open(find.text('Whirlpool Galaxy'));
    await tester.open(find.byTooltip('Add to plan'));
    expect(find.byTooltip('Remove from plan'), findsOneWidget);
    await tester.open(find.text('Log sighting'));
    await tester.open(find.text('Save sighting'));
    expect(find.byTooltip('Add to plan'), findsOneWidget);
    await tester.open(find.text('You saw it once'));
    await _finish(tester);
  });

  testWidgets('changing the site changes the night', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Lisbon'));
    await tester.open(find.text('San Pedro de Atacama'));
    await tester.pageBack();
    await settle(tester);
    expect(find.text('San Pedro de Atacama'), findsOneWidget);
    expect(find.text('Lisbon'), findsNothing);
    await _finish(tester);
  });
}
