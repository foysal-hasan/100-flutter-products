import 'package:quizarena/core/core.dart';

import '../domain/duel.dart';
import '../domain/game_record.dart';
import '../domain/player.dart';
import '../domain/question.dart';
import '../domain/quiz.dart';

DateTime _time(Object? value) => DateTime.parse(value! as String).toLocal();
String _iso(DateTime value) => value.toUtc().toIso8601String();
int _int(Object? value) => (value! as num).toInt();
List<Json> _list(Object? value) => (value! as List<dynamic>).cast<Json>();
Set<String> _strings(Object? value) =>
    (value! as List<dynamic>).cast<String>().toSet();
QuizCategory? _category(Object? value) =>
    value == null ? null : QuizCategory.values.byName(value as String);

Question questionFromJson(Json json) => Question(
  id: json['id'] as String,
  category: QuizCategory.values.byName(json['category'] as String),
  difficulty: Difficulty.values.byName(json['difficulty'] as String),
  text: json['text'] as String,
  options: (json['options'] as List<dynamic>).cast<String>(),
  answer: _int(json['answer']),
  explanation: json['explanation'] as String? ?? '',
);

Json questionToJson(Question q) => {
  'id': q.id,
  'category': q.category.name,
  'difficulty': q.difficulty.name,
  'text': q.text,
  'options': q.options,
  'answer': q.answer,
  'explanation': q.explanation,
};

Quiz quizFromJson(Json json) => Quiz(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  category: QuizCategory.values.byName(json['category'] as String),
  author: json['author'] as String,
  createdAt: _time(json['createdAt']),
  questions: _list(json['questions']).map(questionFromJson).toList(),
);

Json quizToJson(Quiz quiz) => {
  'id': quiz.id,
  'title': quiz.title,
  'description': quiz.description,
  'category': quiz.category.name,
  'author': quiz.author,
  'createdAt': _iso(quiz.createdAt),
  'questions': quiz.questions.map(questionToJson).toList(),
};

GameRecord gameFromJson(Json json) => GameRecord(
  id: json['id'] as String,
  mode: GameMode.values.byName(json['mode'] as String),
  label: json['label'] as String,
  category: _category(json['category']),
  refId: json['refId'] as String? ?? '',
  playedAt: _time(json['playedAt']),
  seconds: _int(json['seconds']),
  answers: [
    for (final a in _list(json['answers']))
      GivenAnswer(
        questionId: a['questionId'] as String,
        picked: (a['picked'] as num?)?.toInt(),
        isCorrect: a['isCorrect'] as bool,
        points: _int(a['points']),
      ),
  ],
);

Json gameToJson(GameRecord game) => {
  'id': game.id,
  'mode': game.mode.name,
  'label': game.label,
  'category': game.category?.name,
  'refId': game.refId,
  'playedAt': _iso(game.playedAt),
  'seconds': game.seconds,
  'answers': [
    for (final a in game.answers)
      {
        'questionId': a.questionId,
        'picked': a.picked,
        'isCorrect': a.isCorrect,
        'points': a.points,
      },
  ],
};

Duel duelFromJson(Json json) => Duel(
  id: json['id'] as String,
  opponentId: json['opponentId'] as String,
  category: _category(json['category']),
  questionIds: (json['questionIds'] as List<dynamic>).cast<String>(),
  createdAt: _time(json['createdAt']),
  myPoints: (json['myPoints'] as List<dynamic>).cast<int>(),
  theirPoints: (json['theirPoints'] as List<dynamic>).cast<int>(),
  repliesAt: _time(json['repliesAt']),
  startedByMe: json['startedByMe'] as bool,
);

Json duelToJson(Duel duel) => {
  'id': duel.id,
  'opponentId': duel.opponentId,
  'category': duel.category?.name,
  'questionIds': duel.questionIds,
  'createdAt': _iso(duel.createdAt),
  'myPoints': duel.myPoints,
  'theirPoints': duel.theirPoints,
  'repliesAt': _iso(duel.repliesAt),
  'startedByMe': duel.startedByMe,
};

Player playerFromJson(Json json) => Player(
  id: json['id'] as String,
  coins: _int(json['coins']),
  lifelines: {
    for (final MapEntry(:key, :value) in (json['lifelines'] as Json).entries)
      Lifeline.values.byName(key): _int(value),
  },
  savedIds: _strings(json['savedIds']),
  claimed: _strings(json['claimed']),
  readNotices: _strings(json['readNotices']),
);

Json playerToJson(Player player) => {
  'id': player.id,
  'coins': player.coins,
  'lifelines': {
    for (final MapEntry(:key, :value) in player.lifelines.entries)
      key.name: value,
  },
  'savedIds': player.savedIds.toList(),
  'claimed': player.claimed.toList(),
  'readNotices': player.readNotices.toList(),
};

Rival rivalFromJson(Json json) => Rival(
  id: json['id'] as String,
  name: json['name'] as String,
  motto: json['motto'] as String,
  skill: (json['skill'] as num).toDouble(),
  favourite: QuizCategory.values.byName(json['favourite'] as String),
  earlierPoints: _int(json['earlierPoints']),
  weekPoints: (json['weekPoints'] as List<dynamic>).cast<int>(),
  isFriend: json['isFriend'] as bool,
);

Json rivalToJson(Rival rival) => {
  'id': rival.id,
  'name': rival.name,
  'motto': rival.motto,
  'skill': rival.skill,
  'favourite': rival.favourite.name,
  'earlierPoints': rival.earlierPoints,
  'weekPoints': rival.weekPoints,
  'isFriend': rival.isFriend,
};
