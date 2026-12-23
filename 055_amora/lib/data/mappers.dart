import 'package:amora/core/core.dart';

import '../domain/date_plan.dart';
import '../domain/own_profile.dart';
import '../domain/profile.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

List<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<String>();

Map<String, int> _quiz(Object? value) =>
    (value as Json? ?? const {}).cast<String, int>();

List<PromptAnswer> _prompts(Object? value) => [
  for (final p in (value as List<dynamic>? ?? const []).cast<Json>())
    PromptAnswer(question: p['question'] as String, text: p['text'] as String),
];

List<Json> _promptsToJson(List<PromptAnswer> prompts) => [
  for (final p in prompts) {'question': p.question, 'text': p.text},
];

Portrait _portrait(Object? value) {
  final json = value as Json? ?? const {};
  return Portrait(
    skin: json['skin'] as int? ?? 0,
    hair: json['hair'] as int? ?? 0,
    style: json['style'] as int? ?? 0,
    top: json['top'] as int? ?? 0,
    backdrop: json['backdrop'] as int? ?? 0,
  );
}

Json _portraitToJson(Portrait p) => {
  'skin': p.skin,
  'hair': p.hair,
  'style': p.style,
  'top': p.top,
  'backdrop': p.backdrop,
};

Profile profileFromJson(Json json) => Profile(
  id: json['id'] as String,
  name: json['name'] as String,
  age: json['age'] as int,
  gender: Gender.values.byName(json['gender'] as String),
  job: json['job'] as String,
  home: json['home'] as String,
  distanceKm: json['distanceKm'] as int,
  intention: Intention.values.byName(json['intention'] as String),
  interests: _strings(json['interests']),
  prompts: _prompts(json['prompts']),
  portrait: _portrait(json['portrait']),
  quiz: _quiz(json['quiz']),
  isVerified: json['isVerified'] as bool? ?? false,
  likedYouAt: _date(json['likedYouAt']),
  likedYouNote: json['likedYouNote'] as String? ?? '',
  likedYourPrompt: json['likedYourPrompt'] as String?,
  decision: Decision.values.byName(json['decision'] as String? ?? 'none'),
  decidedAt: _date(json['decidedAt']),
  yourNote: json['yourNote'] as String? ?? '',
  isEnded: json['isEnded'] as bool? ?? false,
  messages: [
    for (final m
        in (json['messages'] as List<dynamic>? ?? const []).cast<Json>())
      ChatLine(
        id: m['id'] as String,
        text: m['text'] as String,
        isMine: m['isMine'] as bool,
        at: DateTime.parse(m['at'] as String),
        isRead: m['isRead'] as bool? ?? true,
        dateId: m['dateId'] as String?,
      ),
  ],
);

Json profileToJson(Profile p) => {
  'id': p.id,
  'name': p.name,
  'age': p.age,
  'gender': p.gender.name,
  'job': p.job,
  'home': p.home,
  'distanceKm': p.distanceKm,
  'intention': p.intention.name,
  'interests': p.interests,
  'prompts': _promptsToJson(p.prompts),
  'portrait': _portraitToJson(p.portrait),
  'quiz': p.quiz,
  'isVerified': p.isVerified,
  'likedYouAt': p.likedYouAt?.toIso8601String(),
  'likedYouNote': p.likedYouNote,
  'likedYourPrompt': p.likedYourPrompt,
  'decision': p.decision.name,
  'decidedAt': p.decidedAt?.toIso8601String(),
  'yourNote': p.yourNote,
  'isEnded': p.isEnded,
  'messages': [
    for (final m in p.messages)
      {
        'id': m.id,
        'text': m.text,
        'isMine': m.isMine,
        'at': m.at.toIso8601String(),
        'isRead': m.isRead,
        'dateId': m.dateId,
      },
  ],
};

OwnProfile ownFromJson(Json json) => OwnProfile(
  ownerId: json['ownerId'] as String,
  birthDate: DateTime.parse(json['birthDate'] as String),
  gender: Gender.values.byName(json['gender'] as String),
  job: json['job'] as String? ?? '',
  home: json['home'] as String? ?? '',
  intention: Intention.values.byName(json['intention'] as String),
  interests: _strings(json['interests']),
  prompts: _prompts(json['prompts']),
  quiz: _quiz(json['quiz']),
  portrait: _portrait(json['portrait']),
  isPaused: json['isPaused'] as bool? ?? false,
);

Json ownToJson(OwnProfile p) => {
  'id': p.id,
  'ownerId': p.ownerId,
  'birthDate': p.birthDate.toIso8601String(),
  'gender': p.gender.name,
  'job': p.job,
  'home': p.home,
  'intention': p.intention.name,
  'interests': p.interests,
  'prompts': _promptsToJson(p.prompts),
  'quiz': p.quiz,
  'portrait': _portraitToJson(p.portrait),
  'isPaused': p.isPaused,
};

DatePlan dateFromJson(Json json) => DatePlan(
  id: json['id'] as String,
  profileId: json['profileId'] as String,
  idea: json['idea'] as String,
  place: json['place'] as String,
  at: DateTime.parse(json['at'] as String),
  isMine: json['isMine'] as bool,
  status: DateStatus.values.byName(json['status'] as String),
  afterglow: json['afterglow'] == null
      ? null
      : Afterglow.values.byName(json['afterglow'] as String),
  note: json['note'] as String? ?? '',
);

Json dateToJson(DatePlan d) => {
  'id': d.id,
  'profileId': d.profileId,
  'idea': d.idea,
  'place': d.place,
  'at': d.at.toIso8601String(),
  'isMine': d.isMine,
  'status': d.status.name,
  'afterglow': d.afterglow?.name,
  'note': d.note,
};
