import 'package:petpals/data/mappers.dart';
import 'package:petpals/data/mock_seed.dart';
import 'package:petpals/domain/application.dart';
import 'package:petpals/domain/care.dart';
import 'package:petpals/domain/home_match.dart';
import 'package:petpals/domain/people.dart';
import 'package:petpals/domain/pet.dart';
import 'package:petpals/domain/pet_view.dart';

import 'support/test_app.dart';

/// A Monday.
final now = DateTime(2026, 6, 15, 12);

Pet pet({
  String id = 'p',
  Species species = Species.dog,
  bool kids = true,
  bool dogs = true,
  bool garden = false,
  int alone = 6,
  Energy energy = Energy.playful,
  String needs = '',
  bool owned = false,
  DateTime? born,
}) => Pet(
  id: id,
  name: 'Rex',
  species: species,
  breed: 'Mix',
  born: born ?? DateTime(2024),
  size: PetSize.medium,
  about: '',
  color: Colors.brown,
  goodWithKids: kids,
  goodWithDogs: dogs,
  needsGarden: garden,
  maxHoursAlone: alone,
  energy: energy,
  specialNeeds: needs,
  owned: owned,
);

AdoptionApplication application(
  String petId, {
  Duration age = Duration.zero,
  DateTime? visit,
  DateTime? closed,
  bool adopted = false,
}) => AdoptionApplication(
  id: 'a_$petId',
  petId: petId,
  applicant: 'Alex',
  phone: '',
  home: '',
  reason: '',
  sentAt: now.subtract(age),
  visitAt: visit,
  closedAt: closed,
  isAdopted: adopted,
);

CareTask task({
  int dueIn = 0,
  int every = 0,
  CareType type = CareType.medicine,
}) => CareTask(
  id: 't',
  petId: 'p',
  type: type,
  title: 'Tablet',
  due: DateTime(2026, 6, 15 + dueIn, 9),
  everyDays: every,
);

CareRecord record(
  double cost,
  DateTime date, [
  CareType type = CareType.food,
]) => CareRecord(
  id: '$cost$date',
  petId: 'p',
  type: type,
  title: 'x',
  date: date,
  cost: cost,
);

WeighIn weight(double kilos, int daysAgo) => WeighIn(
  id: '$daysAgo',
  petId: 'p',
  kilos: kilos,
  date: now.subtract(Duration(days: daysAgo)),
);

void main() {
  group('pets', () {
    test('filters combine and never include family pets', () {
      final pets = mockSeed['pets']!.map(petFromJson).toList();
      expect(
        pets.where((p) => const PetFilter().matches(p, now)),
        hasLength(14),
      );
      const filter = PetFilter(
        species: Species.dog,
        size: PetSize.large,
        kidsOnly: true,
      );
      expect(pets.where((p) => filter.matches(p, now)).map((p) => p.name), [
        'Juno',
        'Bruno',
      ]);
    });

    test('ages count full months', () {
      expect(ageLabel(DateTime(2026, 5, 16), now), 'Under 1 month');
      expect(ageLabel(DateTime(2026, 5, 15), now), '1 month');
      expect(ageLabel(DateTime(2025, 6, 15), now), '1 year');
      expect(ageLabel(DateTime(2025, 6, 16), now), '11 months');
    });

    test('seniors start at seven years', () {
      const seniors = PetFilter(seniorsOnly: true);
      expect(seniors.matches(pet(born: DateTime(2019, 6, 15)), now), isTrue);
      expect(seniors.matches(pet(born: DateTime(2019, 6, 16)), now), isFalse);
    });
  });

  group('home match', () {
    const home = HomeProfile(hoursAlone: 4, isComplete: true);

    test('an easy pet in a fitting home scores full marks', () {
      final match = matchHome(pet(), home);
      expect(match.score, 100);
      expect(match.label, 'Great fit');
    });

    test('children, dogs and cats can rule a pet out', () {
      final match = matchHome(
        pet(kids: false, dogs: false),
        home.copyWith(hasKids: true, hasDogs: true),
      );
      expect(match.blockers, hasLength(2));
      expect(match.score, 30);
      expect(match.isPossible, isFalse);
    });

    test('each worry costs points', () {
      expect(matchHome(pet(garden: true), home).score, 70);
      expect(matchHome(pet(alone: 2), home).score, 80);
      expect(matchHome(pet(energy: Energy.athletic), home).score, 88);
      expect(matchHome(pet(needs: 'Insulin'), home).score, 85);
      expect(
        matchHome(
          pet(needs: 'Insulin'),
          home.copyWith(isExperienced: true),
        ).score,
        100,
      );
    });
  });

  group('applications', () {
    test('move from received to approved', () {
      expect(
        application('p', age: const Duration(hours: 23)).stage(now),
        ApplicationStage.received,
      );
      expect(
        application('p', age: const Duration(hours: 24)).stage(now),
        ApplicationStage.visitOffered,
      );
      final visit = now.subtract(const Duration(minutes: 59));
      expect(
        application('p', visit: visit).stage(now),
        ApplicationStage.visitBooked,
      );
      expect(
        application('p', visit: now.subtract(visitLength)).stage(now),
        ApplicationStage.approved,
      );
      expect(
        application('p', closed: now).stage(now),
        ApplicationStage.withdrawn,
      );
      expect(
        application('p', closed: now, adopted: true).stage(now),
        ApplicationStage.adopted,
      );
    });

    test('two open ones at most, and a withdrawn pet can be tried again', () {
      final open = [application('a'), application('b')];
      expect(applyProblem('c', open, now), contains('2'));
      expect(applyProblem('a', [application('a')], now), contains('already'));
      expect(applyProblem('a', [application('a', closed: now)], now), isNull);
    });

    test('visits skip Mondays, today and taken times', () {
      final slots = visitSlots(now, taken: [DateTime(2026, 6, 16, 10)]);
      expect(slots, hasLength(14));
      expect(slots.first, DateTime(2026, 6, 16, 14));
      expect(slots.any((s) => s.weekday == DateTime.monday), isFalse);
    });

    test('a visit can move until two hours before', () {
      AdoptionApplication at(Duration d) => application('p', visit: now.add(d));
      expect(canChangeVisit(at(const Duration(hours: 2)), now), isTrue);
      expect(canChangeVisit(at(const Duration(minutes: 119)), now), isFalse);
    });
  });

  group('care', () {
    test('the next date counts from the day it was done', () {
      expect(nextDue(task(dueIn: -5, every: 30), now), DateTime(2026, 7, 15));
      expect(nextDue(task(), now), isNull);
    });

    test('a finished vaccine is valid until the next one', () {
      final done = recordOf(task(every: 365, type: CareType.vaccine), 'r', now);
      expect(done.validUntil, DateTime(2027, 6, 15));
      expect(recordOf(task(every: 30), 'r', now).validUntil, isNull);
    });

    test('groups follow the calendar, not the clock', () {
      expect(DueGroup.of(DateTime(2026, 6, 15), now), DueGroup.today);
      expect(DueGroup.of(DateTime(2026, 6, 14, 23), now), DueGroup.overdue);
      expect(DueGroup.of(DateTime(2026, 6, 22), now), DueGroup.week);
      expect(DueGroup.of(DateTime(2026, 6, 23), now), DueGroup.later);
      expect(dueLabel(DateTime(2026, 6, 14), now), '1 day overdue');
    });

    test('weight changes below three percent are steady', () {
      expect(weightTrend([weight(10, 1)]), WeightTrend.unknown);
      expect(
        weightTrend([weight(10.2, 1), weight(10, 40)]),
        WeightTrend.steady,
      );
      expect(
        weightTrend([weight(10.4, 1), weight(10, 40)]),
        WeightTrend.gaining,
      );
      expect(
        weightTrend([weight(9.5, 1), weight(9.6, 8), weight(10, 30)]),
        WeightTrend.losing,
      );
    });

    test('costs are summed in cents and cut by period', () {
      final records = [
        record(0.1, DateTime(2026, 6, 2)),
        record(0.2, DateTime(2026, 6, 3)),
        record(50, DateTime(2026, 4, 3), CareType.checkup),
        record(99, DateTime(2024)),
      ];
      expect(costsByMonth(records, now, months: 3).map((m) => m.cost), [
        50,
        0,
        0.3,
      ]);
      expect(costsByType(records, now).first.type, CareType.checkup);
      expect(costsByType(records, now).last.cost, 0.3);
    });

    test('months wrap around the new year', () {
      final months = costsByMonth(const [], DateTime(2026, 2, 1), months: 4);
      expect(months.first.month, DateTime(2025, 11));
    });

    test('rabbits get no flea treatment in the welcome plan', () {
      var n = 0;
      String id() => '${n++}';
      final rabbit = welcomePlan(pet(species: Species.rabbit), now, id);
      expect(rabbit.any((t) => t.title.contains('Flea')), isFalse);
      expect(
        welcomePlan(pet(), now, id).any((t) => t.title.contains('Flea')),
        isTrue,
      );
    });
  });

  group('inbox', () {
    PetAlert alert(String id, {String by = 'x', double km = 1}) => PetAlert(
      id: id,
      authorId: by,
      isLost: true,
      species: Species.cat,
      color: Colors.grey,
      title: 'Cat',
      details: '',
      place: 'Park',
      distanceKm: km,
      at: now.subtract(const Duration(hours: 3)),
    );

    test('respects lead time, radius and blocks', () {
      final view = PetView(
        meId: 'me',
        pets: [pet(owned: true)],
        tasks: [task(dueIn: 3)],
        alerts: [
          alert('near'),
          alert('far', km: 9),
          alert('bad', by: 'b'),
        ],
        bonds: [Bond(memberId: 'b', kind: BondKind.block, since: now)],
      );
      expect(buildNotices(view, now).map((n) => n.kind).toSet(), {
        NoticeKind.dueSoon,
        NoticeKind.nearbyAlert,
      });
      expect(buildNotices(view, now), hasLength(2));
      expect(
        buildNotices(view, now, remindDays: 1, radiusKm: 10),
        hasLength(2),
      );
    });

    test('tips on own alerts arrive, others do not', () {
      Sighting tip(String alertId) => Sighting(
        id: alertId,
        alertId: alertId,
        authorId: 'x',
        text: 'Seen',
        at: now,
      );
      final view = PetView(
        meId: 'me',
        alerts: [
          alert('mine', by: 'me'),
          alert('other', km: 99),
        ],
        sightings: [tip('mine'), tip('other')],
      );
      expect(buildNotices(view, now).single.alertId, 'mine');
    });

    test('birthdays show up once a year', () {
      final view = PetView(
        meId: 'me',
        pets: [pet(owned: true, born: DateTime(2023, 6, 15))],
      );
      expect(buildNotices(view, now).single.text, 'Rex turns 3 today');
      expect(buildNotices(view, DateTime(2026, 6, 16)), isEmpty);
    });
  });
}
