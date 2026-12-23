import 'package:habitloop/core/core.dart';

import '../domain/challenge.dart';
import '../domain/habit.dart';
import '../domain/insights.dart';
import '../domain/schedule.dart';

String _key(DateTime day) => Fmt.pattern('yyyy-MM-dd', day);

int _int(Object? value) => (value! as num).toInt();

Schedule _scheduleFromJson(Json json) =>
    switch (ScheduleType.values.byName(json['type'] as String)) {
      ScheduleType.weekdays => Schedule.weekdays(
        (json['days'] as List<dynamic>).map(_int).toSet(),
      ),
      ScheduleType.perWeek => Schedule.perWeek(_int(json['count'])),
      ScheduleType.interval => Schedule.interval(_int(json['count'])),
    };

Habit habitFromJson(Json json) => Habit(
  id: json['id'] as String,
  name: json['name'] as String,
  icon: HabitIcon.values.byName(json['icon'] as String),
  color: _int(json['color']),
  kind: HabitKind.values.byName(json['kind'] as String),
  target: _int(json['target']),
  unit: json['unit'] as String? ?? '',
  schedule: _scheduleFromJson(json['schedule'] as Json),
  part: DayPart.values.byName(json['part'] as String),
  cue: json['cue'] as String? ?? '',
  createdAt: DateTime.parse(json['createdAt'] as String),
  log: {
    for (final e in (json['log'] as Json).entries)
      DateTime.parse(e.key): _int(e.value),
  },
  skips: (json['skips'] as List<dynamic>? ?? const [])
      .cast<String>()
      .map(DateTime.parse)
      .toSet(),
  position: _int(json['position']),
  archived: json['archived'] as bool? ?? false,
);

Json habitToJson(Habit habit) => {
  'id': habit.id,
  'name': habit.name,
  'icon': habit.icon.name,
  'color': habit.color,
  'kind': habit.kind.name,
  'target': habit.target,
  'unit': habit.unit,
  'schedule': {
    'type': habit.schedule.type.name,
    'days': habit.schedule.days.toList(),
    'count': habit.schedule.count,
  },
  'part': habit.part.name,
  'cue': habit.cue,
  'createdAt': _key(habit.createdAt),
  'log': {for (final e in habit.log.entries) _key(e.key): e.value},
  'skips': [for (final day in habit.skips) _key(day)],
  'position': habit.position,
  'archived': habit.archived,
};

Pause pauseFromJson(Json json) => Pause(
  id: json['id'] as String,
  start: DateTime.parse(json['start'] as String),
  end: DateTime.parse(json['end'] as String),
  reason: json['reason'] as String? ?? '',
);

Json pauseToJson(Pause pause) => {
  'id': pause.id,
  'start': _key(pause.start),
  'end': _key(pause.end),
  'reason': pause.reason,
};

CheckIn checkInFromJson(Json json) => CheckIn(
  day: DateTime.parse(json['day'] as String),
  mood: _int(json['mood']),
  note: json['note'] as String? ?? '',
);

Json checkInToJson(CheckIn checkIn) => {
  'id': checkIn.id,
  'day': _key(checkIn.day),
  'mood': checkIn.mood,
  'note': checkIn.note,
};

Challenge challengeFromJson(Json json) => Challenge(
  id: json['id'] as String,
  habitId: json['habitId'] as String,
  title: json['title'] as String,
  start: DateTime.parse(json['start'] as String),
  days: _int(json['days']),
  goal: _int(json['goal']),
  reward: json['reward'] as String? ?? '',
);

Json challengeToJson(Challenge challenge) => {
  'id': challenge.id,
  'habitId': challenge.habitId,
  'title': challenge.title,
  'start': _key(challenge.start),
  'days': challenge.days,
  'goal': challenge.goal,
  'reward': challenge.reward,
};
