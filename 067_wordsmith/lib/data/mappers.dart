import 'package:wordsmith/core/core.dart';

import '../domain/progress.dart';
import '../domain/quiz.dart';
import '../domain/review.dart';
import '../domain/sentence.dart';
import '../domain/word.dart';

List<String> _strings(Object? json) =>
    (json as List<dynamic>? ?? const []).cast<String>();

DateTime _date(Object? json) => DateTime.parse(json! as String);

RestRepository<Word> wordRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/words',
  fromJson: (json) => Word(
    id: json['id'] as String,
    term: json['term'] as String,
    phonetic: json['phonetic'] as String? ?? '',
    partOfSpeech: json['partOfSpeech'] as String,
    definition: json['definition'] as String,
    example: json['example'] as String? ?? '',
    origin: json['origin'] as String? ?? '',
    level: WordLevel.values.byName(json['level'] as String? ?? 'c1'),
    synonyms: _strings(json['synonyms']),
    antonyms: _strings(json['antonyms']),
    rootIds: _strings(json['rootIds']),
    isCustom: json['isCustom'] as bool? ?? false,
  ),
  toJson: (w) => {
    'id': w.id,
    'term': w.term,
    'phonetic': w.phonetic,
    'partOfSpeech': w.partOfSpeech,
    'definition': w.definition,
    'example': w.example,
    'origin': w.origin,
    'level': w.level.name,
    'synonyms': w.synonyms,
    'antonyms': w.antonyms,
    'rootIds': w.rootIds,
    'isCustom': w.isCustom,
  },
);

RestRepository<Root> rootRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/roots',
  fromJson: (json) => Root(
    id: json['id'] as String,
    form: json['form'] as String,
    language: json['language'] as String,
    meaning: json['meaning'] as String,
    note: json['note'] as String,
  ),
  toJson: (r) => {
    'id': r.id,
    'form': r.form,
    'language': r.language,
    'meaning': r.meaning,
    'note': r.note,
  },
);

RestRepository<WordList> wordListRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/lists',
  fromJson: (json) => WordList(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String? ?? '',
    wordIds: _strings(json['wordIds']),
  ),
  toJson: (l) => {
    'id': l.id,
    'name': l.name,
    'description': l.description,
    'wordIds': l.wordIds,
  },
);

RestRepository<Review> reviewRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/reviews',
  fromJson: (json) => Review(
    id: json['id'] as String,
    due: _date(json['due']),
    firstSeen: _date(json['firstSeen']),
    intervalDays: json['intervalDays'] as int,
    ease: (json['ease'] as num).toDouble(),
    streak: json['streak'] as int,
    lapses: json['lapses'] as int,
  ),
  toJson: (r) => {
    'id': r.id,
    'due': r.due.toIso8601String(),
    'firstSeen': r.firstSeen.toIso8601String(),
    'intervalDays': r.intervalDays,
    'ease': r.ease,
    'streak': r.streak,
    'lapses': r.lapses,
  },
);

RestRepository<StudyDay> dayRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/days',
  fromJson: (json) => StudyDay(
    id: json['id'] as String,
    answers: json['answers'] as int,
    correct: json['correct'] as int,
  ),
  toJson: (d) => {'id': d.id, 'answers': d.answers, 'correct': d.correct},
);

RestRepository<Sentence> sentenceRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/sentences',
  fromJson: (json) => Sentence(
    id: json['id'] as String,
    wordId: json['wordId'] as String,
    text: json['text'] as String,
    at: _date(json['at']),
  ),
  toJson: (s) => {
    'id': s.id,
    'wordId': s.wordId,
    'text': s.text,
    'at': s.at.toIso8601String(),
  },
);

RestRepository<QuizResult> resultRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/quizzes',
  fromJson: (json) => QuizResult(
    id: json['id'] as String,
    at: _date(json['at']),
    mode: QuizMode.values.byName(json['mode'] as String),
    source: json['source'] as String,
    total: json['total'] as int,
    missedIds: _strings(json['missedIds']),
  ),
  toJson: (r) => {
    'id': r.id,
    'at': r.at.toIso8601String(),
    'mode': r.mode.name,
    'source': r.source,
    'total': r.total,
    'missedIds': r.missedIds,
  },
);
