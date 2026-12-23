import 'package:worldclock/core/core.dart';

import '../domain/alarm.dart';
import '../domain/meeting.dart';
import '../domain/timing.dart';
import 'city_catalog.dart';
import 'mappers.dart';
import 'seed_people.dart';

const _cities = [
  'london',
  'new-york',
  'tokyo',
  'dhaka',
  'sydney',
  'dubai',
  'san-francisco',
  'berlin',
  'mumbai',
  'sao-paulo',
  'singapore',
];

const _cityLabels = {
  'london': 'Head office',
  'new-york': 'Client site',
  'tokyo': 'Design partner',
  'dhaka': 'Family',
  'berlin': 'Engineering',
};

const _pinned = {'london', 'new-york'};

List<Meeting> _meetings(DateTime now) {
  /// A wall-clock time in [cityId], [days] from today, on a weekday.
  DateTime at(String cityId, int days, int hour, [int minute = 0]) {
    final city = catalogCity(cityId);
    final today = city.timeAt(now.toUtc());
    var day = DateTime.utc(today.year, today.month, today.day + days);
    while (day.weekday > 5) {
      day = day.add(const Duration(days: 1));
    }
    return city.toUtc(day.add(Duration(hours: hour, minutes: minute)));
  }

  return [
    Meeting(
      id: 'm1',
      title: 'Weekly product sync',
      startUtc: at('london', -26, 10),
      durationMinutes: 45,
      anchorCityId: 'london',
      personIds: const ['p1', 'p5', 'p6', 'p9'],
      repeat: MeetingRepeat.weekly,
      notes: 'Roadmap first, then blockers. Keep demos under five minutes.',
    ),
    Meeting(
      id: 'm2',
      title: 'Client review',
      startUtc: at('new-york', 1, 10, 30),
      durationMinutes: 60,
      anchorCityId: 'new-york',
      personIds: const ['p2', 'p1', 'p8'],
      notes: 'Bring the usage report.',
    ),
    Meeting(
      id: 'm3',
      title: 'Design critique',
      startUtc: at('tokyo', -12, 17),
      durationMinutes: 60,
      anchorCityId: 'tokyo',
      personIds: const ['p3', 'p5', 'p14'],
      repeat: MeetingRepeat.fortnightly,
    ),
    Meeting(
      id: 'm4',
      title: 'Platform handover',
      startUtc: at('berlin', 4, 17),
      durationMinutes: 30,
      anchorCityId: 'berlin',
      personIds: const ['p5', 'p10', 'p11'],
      notes: 'On-call rota and open incidents.',
    ),
    Meeting(
      id: 'm5',
      title: 'Family call',
      startUtc: at('dhaka', -20, 20),
      durationMinutes: 40,
      anchorCityId: 'dhaka',
      personIds: const ['p4'],
      repeat: MeetingRepeat.weekly,
    ),
    Meeting(
      id: 'm6',
      title: 'Quarterly numbers',
      startUtc: at('singapore', 8, 15),
      durationMinutes: 90,
      anchorCityId: 'singapore',
      personIds: const ['p13', 'p9', 'p1'],
    ),
    Meeting(
      id: 'm7',
      title: 'Support escalation drill',
      startUtc: at('london', -6, 14),
      durationMinutes: 30,
      anchorCityId: 'london',
      personIds: const ['p7', 'p12'],
      notes: 'Agreed a 20 minute response target.',
    ),
    Meeting(
      id: 'm8',
      title: 'Kick-off with Sao Paulo',
      startUtc: at('sao-paulo', -13, 11),
      durationMinutes: 60,
      anchorCityId: 'sao-paulo',
      personIds: const ['p8', 'p2'],
    ),
    Meeting(
      id: 'm9',
      title: 'Contract walkthrough',
      startUtc: at('dubai', -3, 13),
      durationMinutes: 45,
      anchorCityId: 'dubai',
      personIds: const ['p9'],
    ),
  ];
}

const _alarms = [
  Alarm(
    id: 'a1',
    label: 'Wake up',
    hour: 6,
    minute: 45,
    cityId: 'dhaka',
    weekdays: [1, 2, 3, 4, 5],
  ),
  Alarm(
    id: 'a2',
    label: 'London markets open',
    hour: 8,
    minute: 0,
    cityId: 'london',
    weekdays: [1, 2, 3, 4, 5],
  ),
  Alarm(
    id: 'a3',
    label: 'Call home',
    hour: 19,
    minute: 30,
    cityId: 'dhaka',
    weekdays: [5, 6],
  ),
  Alarm(
    id: 'a4',
    label: 'New York standup',
    hour: 9,
    minute: 15,
    cityId: 'new-york',
    weekdays: [1, 3, 5],
  ),
  Alarm(
    id: 'a5',
    label: 'Ticket sale opens',
    hour: 10,
    minute: 0,
    cityId: 'tokyo',
    isEnabled: false,
  ),
  Alarm(
    id: 'a6',
    label: 'Weekend run',
    hour: 7,
    minute: 30,
    cityId: 'dhaka',
    weekdays: [6, 7],
    isEnabled: false,
  ),
];

const _presets = [
  TimerPreset(id: 't1', label: 'Green tea', seconds: 180),
  TimerPreset(id: 't2', label: 'Soft-boiled egg', seconds: 390),
  TimerPreset(id: 't3', label: 'Focus block', seconds: 1500),
  TimerPreset(id: 't4', label: 'Short break', seconds: 300),
  TimerPreset(id: 't5', label: 'Pasta', seconds: 600),
  TimerPreset(id: 't6', label: 'Laundry', seconds: 2700),
  TimerPreset(id: 't7', label: 'Plank', seconds: 60),
];

List<StopwatchSession> _sessions(DateTime now) => [
  for (final (i, (name, days, laps)) in const [
    ('Park loop, 5 laps', 1, [312400, 305820, 318260, 301170, 296540]),
    ('400 m repeats', 3, [92310, 90870, 91450, 94020, 93380, 89960]),
    ('Presentation rehearsal', 6, [184200, 246750, 402300, 131900]),
    ('Pool lengths', 9, [41230, 42880, 44150, 43020, 45760, 44900, 42410]),
    ('Commute by bike', 14, [1284600]),
    ('Espresso shots', 20, [27400, 29150, 28020]),
  ].indexed)
    StopwatchSession(
      id: 's${i + 1}',
      name: name,
      recordedAt: DateTime(now.year, now.month, now.day - days, 7 + i, 12 * i),
      laps: [for (final ms in laps) Duration(milliseconds: ms)],
    ),
];

final MockSeed mockSeed = {
  'cities': [
    for (final city in _cities.map(catalogCity))
      cityToJson(
        city.copyWith(
          label: _cityLabels[city.id],
          pinned: _pinned.contains(city.id),
        ),
      ),
  ],
  'people': seedPeople.map(personToJson).toList(),
  'meetings': _meetings(DateTime.now()).map(meetingToJson).toList(),
  'alarms': _alarms.map(alarmToJson).toList(),
  'timer_presets': _presets.map(presetToJson).toList(),
  'stopwatch_sessions': _sessions(DateTime.now()).map(sessionToJson).toList(),
};
