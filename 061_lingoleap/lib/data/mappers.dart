import 'package:lingoleap/core/core.dart';

import '../domain/lesson.dart';
import '../domain/session.dart';
import '../domain/story.dart';
import '../domain/word.dart';

export 'learner_mapper.dart';

List<Json> _list(Object? value) => (value! as List<dynamic>).cast<Json>();

/// The course is read-only for learners.
Json readOnly(Object _) => throw UnsupportedError('Course content');

CourseUnit unitFromJson(Json json) => CourseUnit(
  id: json['id'] as String,
  number: (json['number'] as num).toInt(),
  title: json['title'] as String,
  goal: json['goal'] as String,
  tips: [
    for (final tip in _list(json['tips']))
      GrammarTip(
        title: tip['title'] as String,
        body: tip['body'] as String,
        examples: [
          for (final e in _list(tip['examples']))
            (e['es'] as String, e['en'] as String),
        ],
      ),
  ],
);

Lesson lessonFromJson(Json json) => Lesson(
  id: json['id'] as String,
  unitId: json['unitId'] as String,
  title: json['title'] as String,
  icon: json['icon'] as String,
);

Word wordFromJson(Json json) => Word(
  id: json['id'] as String,
  lessonId: json['lessonId'] as String,
  spanish: json['es'] as String,
  english: json['en'] as String,
  article: json['article'] as String,
  example: json['example'] as String,
  exampleEnglish: json['exampleEn'] as String,
  note: json['note'] as String? ?? '',
);

Story storyFromJson(Json json) => Story(
  id: json['id'] as String,
  unitId: json['unitId'] as String,
  title: json['title'] as String,
  summary: json['summary'] as String,
  icon: json['icon'] as String,
  lines: [
    for (final line in _list(json['lines']))
      StoryLine(
        speaker: line['speaker'] as String,
        spanish: line['es'] as String,
        english: line['en'] as String,
      ),
  ],
  questions: [
    for (final q in _list(json['questions']))
      StoryQuestion(
        prompt: q['prompt'] as String,
        options: (q['options'] as List<dynamic>).cast<String>(),
        answer: (q['answer'] as num).toInt(),
      ),
  ],
);

WordMemory memoryFromJson(Json json) => WordMemory(
  id: json['id'] as String,
  dueAt: DateTime.parse(json['dueAt'] as String).toLocal(),
  stage: (json['stage'] as num).toInt(),
  seen: (json['seen'] as num).toInt(),
  correct: (json['correct'] as num).toInt(),
  starred: json['starred'] as bool? ?? false,
  note: json['note'] as String? ?? '',
);

Json memoryToJson(WordMemory m) => {
  'id': m.id,
  'dueAt': m.dueAt.toUtc().toIso8601String(),
  'stage': m.stage,
  'seen': m.seen,
  'correct': m.correct,
  'starred': m.starred,
  'note': m.note,
};

SessionRecord sessionFromJson(Json json) => SessionRecord(
  id: json['id'] as String,
  kind: SessionKind.values.byName(json['kind'] as String),
  refId: json['refId'] as String,
  title: json['title'] as String,
  at: DateTime.parse(json['at'] as String).toLocal(),
  xp: (json['xp'] as num).toInt(),
  correct: (json['correct'] as num).toInt(),
  total: (json['total'] as num).toInt(),
  seconds: (json['seconds'] as num).toInt(),
  mistakes: [
    for (final m in _list(json['mistakes']))
      Mistake(
        prompt: m['prompt'] as String,
        response: m['response'] as String,
        answer: m['answer'] as String,
        wordId: m['wordId'] as String? ?? '',
      ),
  ],
);

Json sessionToJson(SessionRecord r) => {
  'id': r.id,
  'kind': r.kind.name,
  'refId': r.refId,
  'title': r.title,
  'at': r.at.toUtc().toIso8601String(),
  'xp': r.xp,
  'correct': r.correct,
  'total': r.total,
  'seconds': r.seconds,
  'mistakes': [
    for (final m in r.mistakes)
      {
        'prompt': m.prompt,
        'response': m.response,
        'answer': m.answer,
        'wordId': m.wordId,
      },
  ],
};
