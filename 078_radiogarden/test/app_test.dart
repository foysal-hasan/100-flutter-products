import 'package:radiogarden/app.dart';
import 'package:radiogarden/data/mappers.dart';
import 'package:radiogarden/data/mock_seed.dart';
import 'package:radiogarden/domain/airwaves.dart';
import 'package:radiogarden/domain/alerts.dart';
import 'package:radiogarden/domain/station_query.dart';
import 'package:radiogarden/presentation/cubits/tuner_cubit.dart';

import 'support/test_app.dart';

final _stations = mockSeed['stations']!.map(StationMapper.fromJson).toList();

Program _program({
  Set<int> days = const {1, 2, 3, 4, 5, 6, 7},
  int start = 22 * 60,
  int minutes = 180,
}) => Program(
  id: 'p',
  stationId: 'r4',
  title: 'Late',
  host: 'H',
  description: '',
  days: days,
  startMinute: start,
  durationMinutes: minutes,
);

Recording _recording(
  DateTime at, {
  String id = 'k',
  int minutes = 60,
  int position = 0,
}) => Recording(
  id: id,
  stationId: 'r4',
  title: 'Take $id',
  startsAt: at,
  durationMinutes: minutes,
  kbps: 128,
  positionSeconds: position,
);

Alarm _alarm({int minute = 420, Set<int> days = const {}, bool isOn = true}) =>
    Alarm(
      id: 'a',
      minute: minute,
      days: days,
      stationId: 'r1',
      label: '',
      isOn: isOn,
    );

void main() {
  smokeTest(
    name: 'radiogarden',
    seed: mockSeed,
    app: (s) => RadiogardenApp(services: s),
  );

  group('dial', () {
    test('locks near a station and seeks with wrap-around', () {
      expect(FmBand.stationAt(94.2, _stations)?.id, 'r4');
      expect(FmBand.stationAt(94.6, _stations), isNull);
      expect(FmBand.seek(94.1, _stations, up: true)?.id, 'r15');
      expect(FmBand.seek(107.9, _stations, up: true)?.id, 'r1');
      expect(FmBand.clamp(200), FmBand.max);
    });

    test('signal fades with distance', () {
      expect(FmBand.signal(94.1, _stations), 1);
      expect(FmBand.signal(94.3, _stations), closeTo(0.6, 0.001));
    });

    test('new stations need a free spot', () {
      expect(FmBand.problem('94.3', _stations), contains('Northlight'));
      expect(FmBand.problem('94.4', _stations), isNull);
      expect(FmBand.problem('94.1', _stations, exceptId: 'r4'), isNull);
      expect(FmBand.problem('120', _stations), contains('87.5'));
      expect(FmBand.problem('abc', _stations), isNotNull);
    });
  });

  group('presets', () {
    test('removing closes the gap', () {
      final changes = Presets.toggle(_stations, _stations[0]);
      expect(changes.first.presetSlot, isNull);
      expect(changes.skip(1).map((s) => s.presetSlot), [0, 1, 2, 3, 4]);
    });

    test('the ninth preset is refused', () {
      final full = [
        for (final (i, s) in _stations.indexed) s.withSlot(i < 8 ? i : null),
      ];
      expect(Presets.toggle(full, full[8]), isEmpty);
    });

    test('moving renumbers only what changed', () {
      final changes = Presets.move(_stations, 0, 1);
      expect(changes, hasLength(2));
    });
  });

  group('programmes', () {
    test('a show past midnight is still on air', () {
      final p = _program(days: {1});
      // Tuesday 00:30, started Monday 22:00.
      expect(
        p.airingSince(DateTime(2026, 3, 10, 0, 30)),
        DateTime(2026, 3, 9, 22),
      );
      expect(p.airingSince(DateTime(2026, 3, 10, 1)), isNull);
    });

    test('next start skips to the following week', () {
      final p = _program(days: {1});
      expect(p.nextStart(DateTime(2026, 3, 9, 22)), DateTime(2026, 3, 16, 22));
      expect(p.nextStart(DateTime(2026, 3, 9, 21)), DateTime(2026, 3, 9, 22));
    });

    test('labels read naturally', () {
      expect(describeDays({6, 7}), 'Weekends');
      expect(describeDays({3, 1}), 'Mon, Wed');
      expect(_program().timeLabel, '22:00 to 01:00');
    });
  });

  group('recordings', () {
    final now = DateTime(2026, 3, 9, 12);

    String? check(Recording r, List<Recording> all, {int limit = 500}) =>
        recordingProblem(r, all, now: now, limitMegabytes: limit);

    test('back-to-back is fine, overlap is not', () {
      final first = _recording(DateTime(2026, 3, 9, 20));
      expect(
        check(_recording(DateTime(2026, 3, 9, 21), id: 'n'), [first]),
        isNull,
      );
      expect(
        check(_recording(DateTime(2026, 3, 9, 20, 59), id: 'n'), [first]),
        contains('Take k'),
      );
      expect(check(first, [first]), isNull);
    });

    test('space and past times are checked', () {
      final hour = _recording(DateTime(2026, 3, 9, 20));
      expect(hour.megabytes, 57.6);
      expect(check(hour, const [], limit: 57), contains('space'));
      expect(
        check(_recording(DateTime(2026, 3, 9, 9)), const []),
        contains('passed'),
      );
    });

    test('status follows the clock and position is clamped', () {
      final r = _recording(DateTime(2026, 3, 9, 12));
      expect(r.statusAt(now), RecordingStatus.recording);
      expect(r.statusAt(DateTime(2026, 3, 9, 13)), RecordingStatus.ready);
      expect(r.at(99999).positionSeconds, 3600);
    });
  });

  group('alarms', () {
    // A Friday.
    final now = DateTime(2026, 3, 13, 8);

    test('a weekday alarm skips the weekend', () {
      expect(
        _alarm(days: {1, 2, 3, 4, 5}).nextRing(now),
        DateTime(2026, 3, 16, 7),
      );
      expect(_alarm().nextRing(now), DateTime(2026, 3, 14, 7));
      expect(_alarm(isOn: false).nextRing(now), isNull);
    });

    test('rings once when the clock passes it', () {
      final alarms = [_alarm(minute: 480)];
      final before = DateTime(2026, 3, 13, 7, 59, 59);
      expect(dueAlarm(alarms, before, now), isNotNull);
      expect(
        dueAlarm(alarms, now, now.add(const Duration(seconds: 1))),
        isNull,
      );
    });
  });

  group('tuner', () {
    test('sleep timer fades, then stops playback', () async {
      final cubit = TunerCubit()
        ..play(_stations.first)
        ..setSleep(const Duration(seconds: 2));
      expect(cubit.state.volume, closeTo(2 / 60, 0.001));
      cubit.tick();
      expect(cubit.state.isPlaying, isTrue);
      cubit.tick();
      expect(cubit.state.isPlaying, isFalse);
      expect(cubit.state.sleepRemaining, isNull);
      await cubit.close();
    });

    test('short visits are not logged', () async {
      var now = DateTime(2026);
      final sessions = <Session>[];
      final cubit = TunerCubit(onSession: sessions.add, clock: () => now)
        ..play(_stations[0]);
      now = now.add(const Duration(seconds: 10));
      cubit.play(_stations[1]);
      now = now.add(const Duration(minutes: 5));
      cubit.stop();
      expect(sessions.single.stationId, _stations[1].id);
      expect(sessions.single.seconds, 300);
      await cubit.close();
    });
  });

  test('songs are repeatable and talk stations have none', () {
    final tracks = mockSeed['tracks']!.map(TrackMapper.fromJson).toList();
    final at = DateTime(2026, 3, 9, 12);
    final jazz = _stations.first;
    expect(
      Playlist.at(jazz, at, tracks),
      Playlist.at(jazz, at.add(const Duration(minutes: 3)), tracks),
    );
    expect(Playlist.recent(jazz, at, tracks), hasLength(8));
    final talk = _stations.firstWhere((s) => s.genre == 'Talk');
    expect(Playlist.at(talk, at, tracks), isNull);
  });

  test('listening stats stay inside the window', () {
    final now = DateTime(2026, 3, 9, 12);
    Session session(DateTime at) =>
        Session(id: '$at', stationId: 'r1', startedAt: at, seconds: 600);
    final stats = ListeningStats(
      [session(DateTime(2026, 3, 9, 1)), session(DateTime(2026, 3, 2, 23))],
      _stations,
      days: 7,
      now: now,
    );
    expect(stats.totalSeconds, 600);
    expect(stats.perDay.last, 600);
    expect(describeSeconds(7500), '2 h 5 min');
  });

  test('station search covers frequency and genre', () {
    expect(const StationQuery(text: '94.1').apply(_stations).single.id, 'r4');
    expect(
      const StationQuery(genre: 'Jazz').apply(_stations).map((s) => s.id),
      ['r1', 'r17'],
    );
  });

  test('alerts announce followed shows and finished recordings', () {
    final air = Airwaves(
      stations: _stations,
      programs: [_program()],
      follows: const [Follow(id: 'p')],
      recordings: [_recording(DateTime(2026, 3, 9, 8))],
    );
    List<AlertKind> kinds(DateTime now, int ahead) => [
      for (final a in alertsFor(
        air,
        now: now,
        aheadHours: ahead,
        limitMegabytes: 500,
      ))
        a.kind,
    ];
    expect(kinds(DateTime(2026, 3, 9, 12), 1), [AlertKind.recorded]);
    expect(kinds(DateTime(2026, 3, 9, 21, 30), 1), [
      AlertKind.soon,
      AlertKind.recorded,
    ]);
    expect(kinds(DateTime(2026, 3, 9, 23), 1).first, AlertKind.onAir);
  });

  test('seed data is consistent', () {
    final programs = mockSeed['programs']!.map(ProgramMapper.fromJson);
    final cities = mockSeed['cities']!.map((c) => c['id']).toSet();
    expect(
      programs.every((p) => _stations.any((s) => s.id == p.stationId)),
      isTrue,
    );
    expect(_stations.every((s) => cities.contains(s.city)), isTrue);
    for (final s in _stations) {
      expect(FmBand.problem(s.megahertz, _stations, exceptId: s.id), isNull);
    }
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'radiogarden',
      seed: mockSeed,
      app: (s) => RadiogardenApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('seek to a station, then play', (tester) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Seek up'));
    await settle(tester);
    expect(find.text('95.1'), findsWidgets);
    await tester.tap(find.byTooltip('Play'));
    await settle(tester);
    expect(find.byTooltip('Pause'), findsOneWidget);
    await close(tester);
  });

  testWidgets('adding a station checks the dial, then lists it', (
    tester,
  ) async {
    await launch(tester);
    await tester.tab(3);
    await tester.open(find.text('Add'));
    await tester.enterText(find.byType(TextFormField).at(0), 'Pirate Bay FM');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'https://pirate.example.com/live',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '94.2');
    await tester.open(find.text('City'));
    await tester.tap(find.text('Oslo').last);
    await settle(tester);
    await tester.open(find.text('Genre'));
    await tester.tap(find.text('Rock').last);
    await settle(tester);
    await tester.open(find.text('Save station'));
    expect(find.textContaining('Too close to Northlight'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(2), '94.6');
    await tester.open(find.text('Save station'));
    expect(find.text('Pirate Bay FM'), findsOneWidget);
    await close(tester);
  });
}
