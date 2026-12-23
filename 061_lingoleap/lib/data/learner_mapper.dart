import 'package:lingoleap/core/core.dart';

import '../domain/learner.dart';
import '../domain/league.dart';

String _day(DateTime day) => Fmt.pattern('y-MM-dd', day);

Set<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<String>().toSet();

Learner learnerFromJson(Json json) => Learner(
  id: json['id'] as String,
  hearts: (json['hearts'] as num).toInt(),
  heartsUpdatedAt: DateTime.parse(json['heartsUpdatedAt'] as String).toLocal(),
  gems: (json['gems'] as num).toInt(),
  freezes: (json['freezes'] as num).toInt(),
  boosts: (json['boosts'] as num).toInt(),
  completed: _strings(json['completed']),
  stories: _strings(json['stories']),
  xpByDay: {
    for (final MapEntry(:key, :value) in (json['xpByDay'] as Json).entries)
      DateTime.parse(key): (value as num).toInt(),
  },
  frozenDays: _strings(json['frozenDays']).map(DateTime.parse).toSet(),
  claimed: _strings(json['claimed']),
  readNotices: _strings(json['readNotices']),
);

Json learnerToJson(Learner learner) => {
  'id': learner.id,
  'hearts': learner.hearts,
  'heartsUpdatedAt': learner.heartsUpdatedAt.toUtc().toIso8601String(),
  'gems': learner.gems,
  'freezes': learner.freezes,
  'boosts': learner.boosts,
  'completed': learner.completed.toList(),
  'stories': learner.stories.toList(),
  'xpByDay': {
    for (final MapEntry(:key, :value) in learner.xpByDay.entries)
      _day(key): value,
  },
  'frozenDays': learner.frozenDays.map(_day).toList(),
  'claimed': learner.claimed.toList(),
  'readNotices': learner.readNotices.toList(),
};

Rival rivalFromJson(Json json) => Rival(
  id: json['id'] as String,
  name: json['name'] as String,
  learning: json['learning'] as String,
  streak: (json['streak'] as num).toInt(),
  dailyXp: (json['dailyXp'] as List<dynamic>).cast<int>(),
);
