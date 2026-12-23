import 'package:fastwindow/core/core.dart';

import '../domain/challenge.dart';
import '../domain/fast.dart';
import '../domain/intake.dart';
import '../domain/schedule.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);

int _int(Object? value) => (value! as num).toInt();

Fast fastFromJson(Json json) => Fast(
  id: json['id'] as String,
  goalHours: _int(json['goalHours']),
  start: _date(json['start']),
  end: json['end'] == null ? null : _date(json['end']),
  feeling: Feeling.values.asNameMap()[json['feeling']],
  note: json['note'] as String? ?? '',
);

Json fastToJson(Fast f) => {
  'id': f.id,
  'goalHours': f.goalHours,
  'start': f.start.toIso8601String(),
  'end': f.end?.toIso8601String(),
  'feeling': f.feeling?.name,
  'note': f.note,
};

FastNote noteFromJson(Json json) => FastNote(
  id: json['id'] as String,
  fastId: json['fastId'] as String,
  at: _date(json['at']),
  feeling: Feeling.values.byName(json['feeling'] as String),
  text: json['text'] as String? ?? '',
);

Json noteToJson(FastNote n) => {
  'id': n.id,
  'fastId': n.fastId,
  'at': n.at.toIso8601String(),
  'feeling': n.feeling.name,
  'text': n.text,
};

DayPlan planFromJson(Json json) => DayPlan(
  weekday: int.parse(json['id'] as String),
  fastHours: _int(json['fastHours']),
  startMinutes: _int(json['startMinutes']),
  isRest: json['isRest'] as bool? ?? false,
);

Json planToJson(DayPlan p) => {
  'id': p.id,
  'fastHours': p.fastHours,
  'startMinutes': p.startMinutes,
  'isRest': p.isRest,
};

Drink drinkFromJson(Json json) => Drink(
  id: json['id'] as String,
  at: _date(json['at']),
  ml: _int(json['ml']),
);

Json drinkToJson(Drink d) => {
  'id': d.id,
  'at': d.at.toIso8601String(),
  'ml': d.ml,
};

Meal mealFromJson(Json json) => Meal(
  id: json['id'] as String,
  at: _date(json['at']),
  kind: MealKind.values.asNameMap()[json['kind']] ?? MealKind.meal,
  title: json['title'] as String,
  note: json['note'] as String? ?? '',
);

Json mealToJson(Meal m) => {
  'id': m.id,
  'at': m.at.toIso8601String(),
  'kind': m.kind.name,
  'title': m.title,
  'note': m.note,
};

Challenge challengeFromJson(Json json) => Challenge(
  id: json['id'] as String,
  kind: ChallengeKind.values.byName(json['kind'] as String),
  title: json['title'] as String,
  target: _int(json['target']),
  from: _date(json['from']),
  to: _date(json['to']),
);

Json challengeToJson(Challenge c) => {
  'id': c.id,
  'kind': c.kind.name,
  'title': c.title,
  'target': c.target,
  'from': c.from.toIso8601String(),
  'to': c.to.toIso8601String(),
};
