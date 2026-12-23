import 'package:museo/app.dart';
import 'package:museo/data/mock_seed.dart';
import 'package:museo/domain/building.dart';
import 'package:museo/domain/museum.dart';
import 'package:museo/domain/tour.dart';
import 'package:museo/domain/visit.dart';
import 'package:museo/presentation/cubits/audio_cubit.dart';

import 'support/test_app.dart';

Artwork _work(String id, {String room = 'a', int stop = 1, int year = 1900}) =>
    Artwork(
      id: id,
      stop: stop,
      exhibitionId: 'e',
      roomId: room,
      title: 'Title $id',
      artistId: 'x',
      artist: 'Someone',
      year: year,
      medium: Medium.painting,
      material: 'Oil',
      size: '',
      story: '',
      style: ArtStyle.geometry,
      color: 0xFF112233,
      audioSeconds: 60,
    );

Room _room(
  String id,
  double x,
  List<String> doors, {
  int floor = 0,
  RoomKind kind = RoomKind.gallery,
}) => Room(
  id: id,
  name: id.toUpperCase(),
  floor: floor,
  kind: kind,
  rect: Rect.fromLTWH(x, 0, 0.2, 1),
  doors: doors,
);

/// a - s0 - l0 - c on the ground floor, s1 - l1 - u above.
final _building = Building([
  _room('a', 0, ['s0']),
  _room('s0', 0.2, ['a', 'l0', 's1'], kind: RoomKind.stairs),
  _room('l0', 0.4, ['s0', 'c', 'l1'], kind: RoomKind.lift),
  _room('c', 0.6, ['l0']),
  _room('s1', 0.2, ['s0', 'l1', 'u'], floor: 1, kind: RoomKind.stairs),
  _room('l1', 0.4, ['s1', 'l0'], floor: 1, kind: RoomKind.lift),
  _room('u', 0, ['s1'], floor: 1),
]);

MuseumEvent _event(String id, int hour, {bool going = false, int booked = 0}) =>
    MuseumEvent(
      id: id,
      title: id,
      kind: 'Talk',
      about: '',
      host: '',
      place: '',
      start: DateTime(2026, 5, 13, hour),
      minutes: 60,
      capacity: 10,
      booked: booked,
      going: going,
    );

void main() {
  smokeTest(
    name: 'museo',
    seed: mockSeed,
    app: (s) => MuseoApp(services: s),
  );

  group('exhibition', () {
    final show = Exhibition(
      id: 'e',
      title: '',
      intro: '',
      essay: '',
      curator: '',
      roomId: 'a',
      opens: DateTime(2026, 5, 1),
      closes: DateTime(2026, 6, 30),
    );

    test('status includes both boundary days', () {
      expect(show.status(DateTime(2026, 4, 30, 23)), ShowStatus.upcoming);
      expect(show.status(DateTime(2026, 5, 1)), ShowStatus.open);
      expect(show.status(DateTime(2026, 6, 9)), ShowStatus.closingSoon);
      expect(show.status(DateTime(2026, 6, 30, 23)), ShowStatus.closingSoon);
      expect(show.status(DateTime(2026, 7, 1)), ShowStatus.closed);
    });

    test('days left never goes negative', () {
      expect(show.daysLeft(DateTime(2026, 6, 27, 23)), 3);
      expect(show.daysLeft(DateTime(2027)), 0);
    });
  });

  test('works filter by era and sort', () {
    final works = [
      _work('a', year: 1990, stop: 2),
      _work('b', year: 1910, stop: 3),
      _work('c', year: 1950),
    ];
    String ids(Iterable<Artwork> w) => w.map((a) => a.id).join();
    expect(ids(filterWorks(works)), 'cab');
    expect(ids(filterWorks(works, sort: WorkSort.oldest)), 'bca');
    expect(ids(filterWorks(works, era: Era.modern)), 'c');
    expect(ids(filterWorks(works, query: '1910')), 'b');
    expect(filterWorks(works, medium: Medium.photo), isEmpty);
  });

  test('transcript cues cover the whole track without gaps', () {
    final cues = transcriptCues('One two. Three? Four five six!', 60);
    expect(cues.map((c) => c.text), ['One two.', 'Three?', 'Four five six!']);
    expect(cues.first.start, 0);
    expect(cues.last.end, closeTo(60, 1e-9));
    expect(cues[1].start, cues[0].end);
    expect(transcriptCues('', 60), isEmpty);
  });

  group('building', () {
    test('takes the stairs unless a step-free route is wanted', () {
      List<String> ids(bool stepFree) => _building
          .route('a', 'u', stepFree: stepFree)!
          .rooms
          .map((r) => r.id)
          .toList();
      expect(ids(false), ['a', 's0', 's1', 'u']);
      expect(ids(true), ['a', 's0', 'l0', 'l1', 's1', 'u']);
    });

    test('describes each step', () {
      expect(_building.route('a', 'u')!.steps, [
        'Go to the stairs',
        'Take the stairs up to upper floor',
        'Arrive at U',
      ]);
    });

    test('same room and unknown rooms', () {
      expect(_building.route('a', 'a')!.metres, 0);
      expect(_building.route('a', 'nowhere'), isNull);
    });

    test('every seeded room is reachable step-free', () {
      final rooms = [
        for (final r in mockSeed['rooms']!)
          Room(
            id: r['id'] as String,
            name: r['name'] as String,
            floor: r['floor'] as int,
            kind: RoomKind.values.byName(r['kind'] as String),
            rect: Rect.zero,
            doors: (r['doors'] as List).cast<String>(),
          ),
      ];
      final building = Building(rooms);
      for (final r in rooms) {
        expect(building.route('hall', r.id, stepFree: true), isNotNull);
        for (final door in r.doors) {
          expect(building.room(door)!.doors, contains(r.id));
        }
      }
    });
  });

  test('tours are timed and put in the shortest order', () {
    final works = [
      _work('far', room: 'u', stop: 9),
      _work('near2', stop: 2),
      _work('near1'),
    ];
    final ordered = shortestOrder(works, _building, from: 'a');
    expect(ordered.map((w) => w.id), ['near1', 'near2', 'far']);
    expect(tourMinutes([_work('x'), _work('y')], _building), 4);
    expect(
      tourMinutes([_work('x'), _work('y', room: 'u')], _building),
      greaterThan(4),
    );
  });

  test('passport counts per room', () {
    final rooms = passport(
      [_work('1'), _work('2'), _work('3', room: 'c')],
      {'2', 'gone'},
    );
    expect(rooms, {'a': (1, 2), 'c': (0, 1)});
  });

  group('visit', () {
    final monday = DateTime(2026, 5, 11);
    final friday = DateTime(2026, 5, 15);

    test('hours: Mondays closed, Fridays late', () {
      expect(Hours.slots(monday), isEmpty);
      expect(Hours.slots(DateTime(2026, 5, 12)).last.hour, 16);
      expect(Hours.slots(friday).last, DateTime(2026, 5, 15, 20));
      expect(Hours.label(DateTime(2026, 5, 10, 18)), 'Opens Tuesday at 10:00');
      expect(Hours.label(DateTime(2026, 5, 12, 9)), 'Opens today at 10:00');
      expect(Hours.isOpen(DateTime(2026, 5, 12, 17, 30)), isFalse);
    });

    test('prices', () {
      const party = Party(adults: 2, concessions: 1, children: 2);
      expect(party.total(withShow: false), 4200);
      expect(party.total(withShow: true), 6000);
    });

    test('orders respect capacity, size and guardians', () {
      final slot = DateTime(2026, 5, 12, 11);
      final now = DateTime(2026, 5, 11);
      final left = placesLeft(
        slot,
        [SlotSale(id: 's', at: slot, sold: 36)],
        [
          Ticket(
            id: 't',
            code: 'A',
            at: slot,
            party: const Party(adults: 2),
            paidCents: 0,
          ),
        ],
      );
      expect(left, 2);
      String? check(Party p, {DateTime? at}) =>
          ticketProblem(p, at ?? slot, left, now);
      expect(check(const Party(adults: 2)), isNull);
      expect(check(const Party(adults: 3)), 'Only 2 places left');
      expect(check(const Party(adults: 0, children: 1)), contains('adult'));
      expect(check(const Party(adults: 9)), isNotNull);
      expect(check(const Party(), at: DateTime(2026, 5, 10)), isNotNull);
    });

    test('tickets are refundable until the day before', () {
      final ticket = Ticket(
        id: 't',
        code: 'A',
        at: DateTime(2026, 5, 12, 11),
        party: const Party(),
        paidCents: 1600,
      );
      expect(ticket.canCancel(DateTime(2026, 5, 11, 23, 59)), isTrue);
      expect(ticket.canCancel(DateTime(2026, 5, 12)), isFalse);
      expect(ticket.isUpcoming(DateTime(2026, 5, 12, 16)), isTrue);
      expect(ticket.cancel().isUpcoming(DateTime(2026, 5, 1)), isFalse);
    });

    test('events reject clashes and full rooms', () {
      final now = DateTime(2026, 5, 1);
      final mine = _event('mine', 14, going: true);
      expect(_event('b', 15).joinProblem([mine], now), isNull);
      expect(_event('b', 14).joinProblem([mine], now), contains('mine'));
      expect(_event('b', 16, booked: 10).joinProblem([], now), isNotNull);
      expect(_event('b', 9).joinProblem([], DateTime(2026, 5, 14)), isNotNull);
    });

    test('Code 39 characters have nine elements, three of them wide', () {
      for (final pattern in code39Patterns.values) {
        expect(pattern.length, 9);
        expect('w'.allMatches(pattern).length, 3);
      }
      expect(code39Patterns.values.toSet(), hasLength(code39Patterns.length));
      expect(code39('MU'), hasLength(4 * 9 + 3));
      expect(() => code39('é'), throwsArgumentError);
    });
  });

  test('seeking stays within the track', () async {
    final cubit = AudioCubit()..toggle(_work('a'));
    cubit.seek(500);
    expect(cubit.state.position, 60);
    expect(cubit.state.ended, isTrue);
    await cubit.close();
  });
}
