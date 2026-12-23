import 'package:codekata/core/core.dart';

import '../domain/challenge.dart';
import '../domain/kata.dart';
import '../domain/progress.dart';

List<String> _strings(Object? json) =>
    (json as List<dynamic>? ?? const []).cast<String>();

DateTime _date(Object? json) => DateTime.parse(json! as String);

RestRepository<Challenge> challengeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/challenges',
  fromJson: (json) => Challenge(
    id: json['id'] as String,
    title: json['title'] as String,
    topic: json['topic'] as String,
    difficulty: Difficulty.values.byName(json['difficulty'] as String),
    description: json['description'] as String,
    functionName: json['functionName'] as String,
    starter: json['starter'] as String,
    tests: [
      for (final t in (json['tests'] as List<dynamic>).cast<Json>())
        TestCase(
          (t['arguments'] as List<dynamic>).cast<Object?>(),
          t['expected'],
          isHidden: t['isHidden'] as bool? ?? false,
        ),
    ],
    hints: _strings(json['hints']),
    solution: json['solution'] as String,
    lesson: json['lesson'] as String,
  ),
  toJson: (c) => {
    'id': c.id,
    'title': c.title,
    'topic': c.topic,
    'difficulty': c.difficulty.name,
    'description': c.description,
    'functionName': c.functionName,
    'starter': c.starter,
    'tests': [
      for (final t in c.tests)
        {
          'arguments': t.arguments,
          'expected': t.expected,
          'isHidden': t.isHidden,
        },
    ],
    'hints': c.hints,
    'solution': c.solution,
    'lesson': c.lesson,
  },
);

RestRepository<Attempt> attemptRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/attempts',
  fromJson: (json) => Attempt(
    id: json['id'] as String,
    code: json['code'] as String,
    updatedAt: _date(json['updatedAt']),
    runs: json['runs'] as int? ?? 0,
    hintsUsed: json['hintsUsed'] as int? ?? 0,
    sawSolution: json['sawSolution'] as bool? ?? false,
    solvedAt: DateTime.tryParse(json['solvedAt'] as String? ?? ''),
  ),
  toJson: (a) => {
    'id': a.id,
    'code': a.code,
    'updatedAt': a.updatedAt.toIso8601String(),
    'runs': a.runs,
    'hintsUsed': a.hintsUsed,
    'sawSolution': a.sawSolution,
    'solvedAt': a.solvedAt?.toIso8601String(),
  },
);

RestRepository<Kata> questionRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/questions',
  fromJson: (json) => Kata(
    id: json['id'] as String,
    track: json['track'] as String,
    topic: json['topic'] as String,
    prompt: json['prompt'] as String,
    code: json['code'] as String,
    options: _strings(json['options']),
    explanation: json['explanation'] as String,
  ),
  toJson: (k) => {
    'id': k.id,
    'track': k.track,
    'topic': k.topic,
    'prompt': k.prompt,
    'code': k.code,
    'options': k.options,
    'explanation': k.explanation,
  },
);

RestRepository<Recall> recallRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/recalls',
  fromJson: (json) => Recall(
    id: json['id'] as String,
    due: _date(json['due']),
    box: json['box'] as int,
    seen: json['seen'] as int,
    correct: json['correct'] as int,
    isStarred: json['isStarred'] as bool? ?? false,
    note: json['note'] as String? ?? '',
  ),
  toJson: (r) => {
    'id': r.id,
    'due': r.due.toIso8601String(),
    'box': r.box,
    'seen': r.seen,
    'correct': r.correct,
    'isStarred': r.isStarred,
    'note': r.note,
  },
);

RestRepository<Concept> conceptRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/concepts',
  fromJson: (json) => Concept(
    id: json['id'] as String,
    title: json['title'] as String,
    summary: json['summary'] as String,
    code: json['code'] as String,
    points: _strings(json['points']),
  ),
  toJson: (c) => {
    'id': c.id,
    'title': c.title,
    'summary': c.summary,
    'code': c.code,
    'points': c.points,
  },
);

RestRepository<PracticeDay> dayRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/days',
  fromJson: (json) => PracticeDay(
    id: json['id'] as String,
    answers: json['answers'] as int,
    correct: json['correct'] as int,
    points: json['points'] as int,
  ),
  toJson: (d) => {
    'id': d.id,
    'answers': d.answers,
    'correct': d.correct,
    'points': d.points,
  },
);

RestRepository<Snippet> snippetRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/snippets',
  fromJson: (json) => Snippet(
    id: json['id'] as String,
    title: json['title'] as String,
    code: json['code'] as String,
    updatedAt: _date(json['updatedAt']),
  ),
  toJson: (s) => {
    'id': s.id,
    'title': s.title,
    'code': s.code,
    'updatedAt': s.updatedAt.toIso8601String(),
  },
);

RestRepository<SprintResult> sprintRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/sprints',
  fromJson: (json) => SprintResult(
    id: json['id'] as String,
    track: json['track'] as String,
    correct: json['correct'] as int,
    total: json['total'] as int,
    at: _date(json['at']),
  ),
  toJson: (s) => {
    'id': s.id,
    'track': s.track,
    'correct': s.correct,
    'total': s.total,
    'at': s.at.toIso8601String(),
  },
);
