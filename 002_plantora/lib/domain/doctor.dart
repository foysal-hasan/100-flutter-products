import 'care_schedule.dart';
import 'garden.dart';

enum Symptom {
  yellowLeaves('Yellow leaves'),
  brownTips('Brown, crispy tips'),
  drooping('Drooping'),
  leggy('Long and thin growth'),
  spots('Spots or webbing'),
  noGrowth('No new growth');

  const Symptom(this.label);

  final String label;
}

enum Cause {
  overwatering(
    'Too much water',
    'Let the top half of the soil dry out before the next drink. Empty the '
        'saucer after watering.',
    'su1',
  ),
  underwatering(
    'Not enough water',
    'Water slowly until it runs through, then return to the schedule.',
    null,
  ),
  lowLight(
    'Not enough light',
    'Move it closer to a window over a few days, or to a brighter space.',
    null,
  ),
  dryAir(
    'Air is too dry',
    'Mist every few days or group it with other plants. Keep it away from '
        'heaters.',
    'su6',
  ),
  hungry(
    'Short on nutrients',
    'Feed at half strength while it grows. Pause in winter.',
    'su3',
  ),
  potBound(
    'Outgrown its pot',
    'Look for roots at the drainage hole. Move up one pot size in spring.',
    'su5',
  ),
  pests(
    'Spider mites or scale',
    'Rinse the leaves, wipe both sides and treat weekly for three weeks.',
    'su7',
  );

  const Cause(this.title, this.advice, this.supplyId);

  final String title;
  final String advice;

  /// Product that helps, when there is one.
  final String? supplyId;
}

class Diagnosis {
  const Diagnosis(this.cause, this.likelihood, this.evidence);

  final Cause cause;

  /// From 0 to 100.
  final int likelihood;

  /// What in the plant's own record points to this cause.
  final String evidence;
}

const _typical = {
  Symptom.yellowLeaves: {
    Cause.overwatering: 45,
    Cause.hungry: 25,
    Cause.lowLight: 20,
  },
  Symptom.brownTips: {Cause.dryAir: 45, Cause.underwatering: 35},
  Symptom.drooping: {
    Cause.underwatering: 40,
    Cause.overwatering: 35,
    Cause.potBound: 15,
  },
  Symptom.leggy: {Cause.lowLight: 60, Cause.hungry: 15},
  Symptom.spots: {Cause.pests: 55, Cause.overwatering: 25},
  Symptom.noGrowth: {Cause.hungry: 35, Cause.potBound: 30, Cause.lowLight: 25},
};

/// Ranks causes of [symptom] by how typical they are and by what the care log
/// and the spot of [plant] say.
List<Diagnosis> diagnose({
  required Symptom symptom,
  required GardenPlant plant,
  required CareSchedule schedule,
  required DateTime now,
}) {
  final species = schedule.speciesOf(plant);
  if (species == null) return const [];
  final space = schedule.spaceOf(plant);
  final due = schedule.dueOn(plant, CareKind.water);
  final lateBy = due == null ? 0 : -daysBetween(now, due);
  final recent = schedule.wateringsSince(
    plant,
    now.subtract(const Duration(days: 30)),
  );
  final expected = 30 / schedule.waterInterval(plant, now);
  final feedDue = schedule.dueOn(plant, CareKind.feed);
  final repotDue = schedule.dueOn(plant, CareKind.repot);

  (int, String) weigh(Cause cause) => switch (cause) {
    Cause.overwatering when recent > expected * 1.4 => (
      35,
      'Watered $recent times in 30 days, ${expected.round()} is enough here',
    ),
    Cause.overwatering => (0, 'Your watering looks regular'),
    Cause.underwatering when lateBy > 0 => (
      35,
      'Watering is $lateBy ${lateBy == 1 ? 'day' : 'days'} late',
    ),
    Cause.underwatering => (-15, 'Watering is on schedule'),
    Cause.lowLight when space != null && space.light < species.light => (
      35,
      '${space.name} is darker than it likes',
    ),
    Cause.lowLight => (-10, 'Its spot is bright enough'),
    Cause.dryAir when space != null && space.humidity < species.humidity => (
      35,
      '${space.name} is drier than it likes',
    ),
    Cause.dryAir => (-15, 'Humidity suits it'),
    Cause.hungry when feedDue != null && feedDue.isBefore(now) => (
      25,
      'A feed is due since ${daysBetween(feedDue, now)} days',
    ),
    Cause.hungry => (-10, 'Feeding is up to date'),
    Cause.potBound when repotDue != null && repotDue.isBefore(now) => (
      30,
      'More than 18 months in the same pot',
    ),
    Cause.potBound => (-10, 'The pot is recent enough'),
    Cause.pests => (0, 'Check under the leaves with a torch'),
  };

  return [
    for (final MapEntry(key: cause, value: base) in _typical[symptom]!.entries)
      Diagnosis(cause, (base + weigh(cause).$1).clamp(5, 95), weigh(cause).$2),
  ]..sort((a, b) => b.likelihood.compareTo(a.likelihood));
}
