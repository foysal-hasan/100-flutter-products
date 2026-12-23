import 'package:calmspace/core/core.dart';

import '../domain/breathing.dart';
import '../domain/course.dart';
import '../domain/meditation.dart';
import '../domain/practice.dart';
import '../domain/wellbeing.dart';

List<String> _strings(Object? json) =>
    (json as List<dynamic>? ?? const []).cast<String>();

RestRepository<Meditation> meditationRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/meditations',
      fromJson: (json) => Meditation(
        id: json['id'] as String,
        title: json['title'] as String,
        guide: json['guide'] as String,
        minutes: json['minutes'] as int,
        moods: _strings(json['moods']).map(Mood.values.byName).toList(),
        color: json['color'] as int,
        steps: _strings(json['steps']),
        topic: Topic.values.byName(json['topic'] as String),
        summary: json['summary'] as String? ?? '',
        isFavorite: json['favorite'] as bool? ?? false,
      ),
      toJson: (m) => {
        'id': m.id,
        'title': m.title,
        'guide': m.guide,
        'minutes': m.minutes,
        'moods': [for (final mood in m.moods) mood.name],
        'color': m.color,
        'steps': m.steps,
        'topic': m.topic.name,
        'summary': m.summary,
        'favorite': m.isFavorite,
      },
    );

RestRepository<Guide> guideRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/guides',
  fromJson: (json) => Guide(
    id: json['id'] as String,
    name: json['name'] as String,
    style: json['style'] as String,
    bio: json['bio'] as String,
    color: json['color'] as int,
  ),
  toJson: (g) => {
    'id': g.id,
    'name': g.name,
    'style': g.style,
    'bio': g.bio,
    'color': g.color,
  },
);

RestRepository<Course> courseRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/courses',
  fromJson: (json) => Course(
    id: json['id'] as String,
    title: json['title'] as String,
    summary: json['summary'] as String,
    guide: json['guide'] as String,
    color: json['color'] as int,
    lessons: [
      for (final l in (json['lessons'] as List<dynamic>).cast<Json>())
        Lesson(
          title: l['title'] as String,
          minutes: l['minutes'] as int,
          steps: _strings(l['steps']),
        ),
    ],
  ),
  toJson: (c) => {
    'id': c.id,
    'title': c.title,
    'summary': c.summary,
    'guide': c.guide,
    'color': c.color,
    'lessons': [
      for (final l in c.lessons)
        {'title': l.title, 'minutes': l.minutes, 'steps': l.steps},
    ],
  },
);

RestRepository<Sitting> sittingRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/sittings',
  fromJson: (json) => Sitting(
    id: json['id'] as String,
    title: json['title'] as String,
    date: DateTime.parse(json['date'] as String),
    minutes: json['minutes'] as int,
    meditationId: json['meditationId'] as String?,
    courseId: json['courseId'] as String?,
    lesson: json['lesson'] as int?,
    before: json['before'] as int?,
    after: json['after'] as int?,
  ),
  toJson: (s) => {
    'id': s.id,
    'title': s.title,
    'date': s.date.toIso8601String(),
    'minutes': s.minutes,
    'meditationId': s.meditationId,
    'courseId': s.courseId,
    'lesson': s.lesson,
    'before': s.before,
    'after': s.after,
  },
);

RestRepository<CheckIn> checkInRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/checkins',
  fromJson: (json) => CheckIn(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    level: json['level'] as int,
    feelings: _strings(json['feelings']).map(Mood.values.byName).toList(),
    note: json['note'] as String? ?? '',
  ),
  toJson: (c) => {
    'id': c.id,
    'date': c.date.toIso8601String(),
    'level': c.level,
    'feelings': [for (final f in c.feelings) f.name],
    'note': c.note,
  },
);

RestRepository<JournalEntry> journalRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/journal',
  fromJson: (json) => JournalEntry(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    prompt: json['prompt'] as String,
    text: json['text'] as String,
    sittingId: json['sittingId'] as String?,
  ),
  toJson: (e) => {
    'id': e.id,
    'date': e.date.toIso8601String(),
    'prompt': e.prompt,
    'text': e.text,
    'sittingId': e.sittingId,
  },
);

RestRepository<BreathPattern> patternRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/patterns',
      fromJson: (json) => BreathPattern(
        id: json['id'] as String,
        label: json['label'] as String,
        benefit: json['benefit'] as String,
        seconds: (json['seconds'] as List<dynamic>).cast<int>(),
        custom: true,
      ),
      toJson: (p) => {
        'id': p.id,
        'label': p.label,
        'benefit': p.benefit,
        'seconds': p.seconds,
      },
    );

RestRepository<TimerPreset> timerRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/timers',
  fromJson: (json) => TimerPreset(
    id: json['id'] as String,
    name: json['name'] as String,
    minutes: json['minutes'] as int,
    interval: json['interval'] as int,
  ),
  toJson: (t) => {
    'id': t.id,
    'name': t.name,
    'minutes': t.minutes,
    'interval': t.interval,
  },
);
