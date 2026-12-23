import 'dart:convert';

import 'package:daybook/core/core.dart';

import '../domain/diary_entry.dart';
import '../domain/letter.dart';
import '../domain/prompts.dart';

CrudRepository<DiaryEntry> diaryRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/entries',
  fromJson: entryFromJson,
  toJson: entryToJson,
);

DiaryEntry entryFromJson(Json json) => DiaryEntry(
  id: json['id'] as String,
  date: DateTime.parse(json['date'] as String),
  title: json['title'] as String,
  body: json['body'] as String,
  prompt: json['prompt'] as String? ?? '',
  journalId: json['journalId'] as String? ?? '',
  mood: Mood.values.asNameMap()[json['mood']],
  tags: (json['tags'] as List<dynamic>? ?? const []).cast<String>(),
  place: json['place'] as String? ?? '',
  favourite: json['favourite'] as bool? ?? false,
);

Json entryToJson(DiaryEntry e) => {
  'id': e.id,
  'date': e.date.toIso8601String(),
  'title': e.title,
  'body': e.body,
  'prompt': e.prompt,
  'journalId': e.journalId,
  'mood': e.mood?.name,
  'tags': e.tags,
  'place': e.place,
  'favourite': e.favourite,
};

CrudRepository<Journal> journalRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/journals',
  fromJson: (json) => Journal(
    id: json['id'] as String,
    name: json['name'] as String,
    color: json['color'] as int,
  ),
  toJson: (j) => {'id': j.id, 'name': j.name, 'color': j.color},
);

CrudRepository<Letter> letterRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/letters',
  fromJson: (json) => Letter(
    id: json['id'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    writtenAt: DateTime.parse(json['writtenAt'] as String),
    opensOn: DateTime.parse(json['opensOn'] as String),
    openedAt: json['openedAt'] == null
        ? null
        : DateTime.parse(json['openedAt'] as String),
  ),
  toJson: (l) => {
    'id': l.id,
    'title': l.title,
    'body': l.body,
    'writtenAt': l.writtenAt.toIso8601String(),
    'opensOn': l.opensOn.toIso8601String(),
    'openedAt': l.openedAt?.toIso8601String(),
  },
);

CrudRepository<CustomPrompt> promptRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/prompts',
  fromJson: (json) =>
      CustomPrompt(id: json['id'] as String, text: json['text'] as String),
  toJson: (p) => {'id': p.id, 'text': p.text},
);

/// Keeps one unfinished new entry on the device.
class DraftStore {
  const DraftStore(this._services);

  final AppServices _services;

  String get _key => '${_services.namespace}.draft';

  DiaryEntry? read() {
    final stored = _services.preferences.getString(_key);
    return stored == null ? null : entryFromJson(jsonDecode(stored) as Json);
  }

  void write(DiaryEntry? draft) => draft == null
      ? _services.preferences.remove(_key)
      : _services.preferences.setString(_key, jsonEncode(entryToJson(draft)));
}

/// Stores the passcode of the privacy screen. It keeps other people out of the
/// app but does not encrypt the diary.
class PasscodeStore {
  const PasscodeStore(this._services);

  final AppServices _services;

  String get _key => '${_services.namespace}.passcode';

  String? read() => _services.preferences.getString(_key);

  void write(String? code) => code == null
      ? _services.preferences.remove(_key)
      : _services.preferences.setString(_key, code);
}
