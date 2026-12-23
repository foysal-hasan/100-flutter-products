import 'package:moodlight/core/core.dart';

import '../domain/activity.dart';
import '../domain/calm.dart';
import '../domain/mood_entry.dart';
import '../domain/reflection.dart';

List<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<String>();

MoodEntry moodFromJson(Json json) => MoodEntry(
  id: json['id'] as String,
  at: DateTime.parse(json['at'] as String),
  mood: Mood.values.byName(json['mood'] as String),
  activities: _strings(json['activities']),
  emotions: _strings(json['emotions']),
  note: json['note'] as String? ?? '',
  energy: (json['energy'] as num?)?.toInt(),
  sleepHours: (json['sleepHours'] as num?)?.toDouble(),
  isFavorite: json['isFavorite'] as bool? ?? false,
);

Json moodToJson(MoodEntry e) => {
  'id': e.id,
  'at': e.at.toIso8601String(),
  'mood': e.mood.name,
  'activities': e.activities,
  'emotions': e.emotions,
  'note': e.note,
  'energy': e.energy,
  'sleepHours': e.sleepHours,
  'isFavorite': e.isFavorite,
};

Activity activityFromJson(Json json) => Activity(
  id: json['id'] as String,
  name: json['name'] as String,
  icon: json['icon'] as String,
  group: ActivityGroup.values.asNameMap()[json['group']] ?? ActivityGroup.day,
  isArchived: json['isArchived'] as bool? ?? false,
);

Json activityToJson(Activity a) => {
  'id': a.id,
  'name': a.name,
  'icon': a.icon,
  'group': a.group.name,
  'isArchived': a.isArchived,
};

Goal goalFromJson(Json json) => Goal(
  id: json['id'] as String,
  activityId: json['activityId'] as String,
  perWeek: (json['perWeek'] as num).toInt(),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Json goalToJson(Goal g) => {
  'id': g.id,
  'activityId': g.activityId,
  'perWeek': g.perWeek,
  'createdAt': g.createdAt.toIso8601String(),
};

Reflection reflectionFromJson(Json json) => Reflection(
  id: json['id'] as String,
  prompt: json['prompt'] as String,
  answer: json['answer'] as String,
  at: DateTime.parse(json['at'] as String),
);

Json reflectionToJson(Reflection r) => {
  'id': r.id,
  'prompt': r.prompt,
  'answer': r.answer,
  'at': r.at.toIso8601String(),
};

CalmSession sessionFromJson(Json json) => CalmSession(
  id: json['id'] as String,
  pattern: BreathPattern.values.byName(json['pattern'] as String),
  seconds: (json['seconds'] as num).toInt(),
  at: DateTime.parse(json['at'] as String),
  before: Mood.values.byName(json['before'] as String),
  after: Mood.values.asNameMap()[json['after']],
);

Json sessionToJson(CalmSession s) => {
  'id': s.id,
  'pattern': s.pattern.name,
  'seconds': s.seconds,
  'at': s.at.toIso8601String(),
  'before': s.before.name,
  'after': s.after?.name,
};

SupportItem supportFromJson(Json json) => SupportItem(
  id: json['id'] as String,
  kind: SupportKind.values.byName(json['kind'] as String),
  title: json['title'] as String,
  detail: json['detail'] as String? ?? '',
);

Json supportToJson(SupportItem s) => {
  'id': s.id,
  'kind': s.kind.name,
  'title': s.title,
  'detail': s.detail,
};
