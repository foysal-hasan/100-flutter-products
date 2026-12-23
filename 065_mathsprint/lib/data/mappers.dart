import 'package:mathsprint/core/core.dart';

import '../domain/duel.dart';
import '../domain/player.dart';
import '../domain/preset.dart';
import '../domain/run.dart';
import '../domain/skill.dart';
import '../domain/trick.dart';

DateTime _time(Object? value) => DateTime.parse(value! as String).toLocal();
String _iso(DateTime value) => value.toUtc().toIso8601String();
int _int(Object? value) => (value! as num).toInt();
List<Json> _list(Object? value) => (value! as List<dynamic>).cast<Json>();
Skill _skill(Object? value) => Skill.values.byName(value! as String);

Player playerFromJson(Json json) => Player(
  id: json['id'] as String,
  name: json['name'] as String,
  icon: json['icon'] as String,
  color: _int(json['color']),
  createdAt: _time(json['createdAt']),
  levels: {
    for (final MapEntry(:key, :value) in (json['levels'] as Json).entries)
      _skill(key): _int(value),
  },
  weeklyGoal: _int(json['weeklyGoal']),
);

Json playerToJson(Player player) => {
  'id': player.id,
  'name': player.name,
  'icon': player.icon,
  'color': player.color,
  'createdAt': _iso(player.createdAt),
  'levels': {
    for (final MapEntry(:key, :value) in player.levels.entries) key.name: value,
  },
  'weeklyGoal': player.weeklyGoal,
};

/// Answers use short keys because a run holds dozens of them.
Run runFromJson(Json json) => Run(
  id: json['id'] as String,
  playerId: json['playerId'] as String,
  kind: RunKind.values.byName(json['kind'] as String),
  title: json['title'] as String,
  skill: json['skill'] == null ? null : _skill(json['skill']),
  level: _int(json['level']),
  at: _time(json['at']),
  ms: _int(json['ms']),
  limitSeconds: _int(json['limitSeconds']),
  answers: [
    for (final a in _list(json['answers']))
      Answer(
        problem: Problem(
          skill: _skill(a['s']),
          text: a['q'] as String,
          answer: _int(a['a']),
          fact: a['f'] as String?,
        ),
        given: _int(a['g']),
        ms: _int(a['ms']),
      ),
  ],
);

Json runToJson(Run run) => {
  'id': run.id,
  'playerId': run.playerId,
  'kind': run.kind.name,
  'title': run.title,
  'skill': run.skill?.name,
  'level': run.level,
  'at': _iso(run.at),
  'ms': run.ms,
  'limitSeconds': run.limitSeconds,
  'answers': [
    for (final a in run.answers)
      {
        's': a.problem.skill.name,
        'q': a.problem.text,
        'a': a.problem.answer,
        'f': a.problem.fact,
        'g': a.given,
        'ms': a.ms,
      },
  ],
};

Preset presetFromJson(Json json) => Preset(
  id: json['id'] as String,
  name: json['name'] as String,
  skills: (json['skills'] as List<dynamic>).map(_skill).toSet(),
  level: _int(json['level']),
  seconds: _int(json['seconds']),
  count: _int(json['count']),
);

Json presetToJson(Preset preset) => {
  'id': preset.id,
  'name': preset.name,
  'skills': [for (final s in preset.skills) s.name],
  'level': preset.level,
  'seconds': preset.seconds,
  'count': preset.count,
};

DuelResult duelFromJson(Json json) => DuelResult(
  id: json['id'] as String,
  firstId: json['firstId'] as String,
  secondId: json['secondId'] as String,
  firstScore: _int(json['firstScore']),
  secondScore: _int(json['secondScore']),
  at: _time(json['at']),
);

Json duelToJson(DuelResult duel) => {
  'id': duel.id,
  'firstId': duel.firstId,
  'secondId': duel.secondId,
  'firstScore': duel.firstScore,
  'secondScore': duel.secondScore,
  'at': _iso(duel.at),
};

Trick trickFromJson(Json json) => Trick(
  id: json['id'] as String,
  title: json['title'] as String,
  skill: _skill(json['skill']),
  drill: Drill.values.byName(json['drill'] as String),
  summary: json['summary'] as String,
  why: json['why'] as String,
  examples: [
    for (final e in _list(json['examples']))
      WorkedExample(
        problem: e['problem'] as String,
        steps: (e['steps'] as List<dynamic>).cast<String>(),
        answer: e['answer'] as String,
      ),
  ],
);

/// Tricks are read-only.
Json readOnly(Object _) => throw UnsupportedError('Read-only content');
