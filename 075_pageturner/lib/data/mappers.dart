import 'package:pageturner/core/core.dart';

import '../domain/annotations.dart';
import '../domain/book.dart';
import '../domain/habit.dart';
import '../domain/progress.dart';
import '../domain/vocabulary.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

Book bookFromJson(Json json) => Book(
  id: json['id'] as String,
  title: json['title'] as String,
  author: json['author'] as String,
  genre: json['genre'] as String,
  year: json['year'] as int,
  blurb: json['blurb'] as String,
  colorValue: (json['color'] as num).toInt(),
  motif: json['motif'] as String,
  chapters: [
    for (final c in (json['chapters'] as List<dynamic>).cast<Json>())
      Chapter(c['title'] as String, c['text'] as String),
  ],
  communityStars: (json['communityStars'] as num? ?? 0).toDouble(),
  isInLibrary: json['isInLibrary'] as bool? ?? false,
  stars: json['stars'] as int? ?? 0,
  review: json['review'] as String? ?? '',
);

Json bookToJson(Book b) => {
  'id': b.id,
  'title': b.title,
  'author': b.author,
  'genre': b.genre,
  'year': b.year,
  'blurb': b.blurb,
  'color': b.colorValue,
  'motif': b.motif,
  'chapters': [
    for (final c in b.chapters) {'title': c.title, 'text': c.text},
  ],
  'communityStars': b.communityStars,
  'isInLibrary': b.isInLibrary,
  'stars': b.stars,
  'review': b.review,
};

Shelf shelfFromJson(Json json) => Shelf(
  id: json['id'] as String,
  name: json['name'] as String,
  bookIds: (json['bookIds'] as List<dynamic>).cast<String>(),
);

Json shelfToJson(Shelf s) => {'id': s.id, 'name': s.name, 'bookIds': s.bookIds};

ReadingProgress progressFromJson(Json json) => ReadingProgress(
  id: json['id'] as String,
  position: Locator(json['chapter'] as int, json['offset'] as int),
  furthest: Locator(
    json['furthestChapter'] as int,
    json['furthestOffset'] as int,
  ),
  lastReadAt: _date(json['lastReadAt']),
  finishedAt: _date(json['finishedAt']),
);

Json progressToJson(ReadingProgress p) => {
  'id': p.id,
  'chapter': p.position.chapter,
  'offset': p.position.offset,
  'furthestChapter': p.furthest.chapter,
  'furthestOffset': p.furthest.offset,
  'lastReadAt': p.lastReadAt?.toIso8601String(),
  'finishedAt': p.finishedAt?.toIso8601String(),
};

Bookmark bookmarkFromJson(Json json) => Bookmark(
  id: json['id'] as String,
  bookId: json['bookId'] as String,
  at: Locator(json['chapter'] as int, json['offset'] as int),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Json bookmarkToJson(Bookmark b) => {
  'id': b.id,
  'bookId': b.bookId,
  'chapter': b.at.chapter,
  'offset': b.at.offset,
  'createdAt': b.createdAt.toIso8601String(),
};

Highlight highlightFromJson(Json json) => Highlight(
  id: json['id'] as String,
  bookId: json['bookId'] as String,
  chapter: json['chapter'] as int,
  start: json['start'] as int,
  end: json['end'] as int,
  color: HighlightColor.values.byName(json['color'] as String),
  note: json['note'] as String? ?? '',
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Json highlightToJson(Highlight h) => {
  'id': h.id,
  'bookId': h.bookId,
  'chapter': h.chapter,
  'start': h.start,
  'end': h.end,
  'color': h.color.name,
  'note': h.note,
  'createdAt': h.createdAt.toIso8601String(),
};

Word wordFromJson(Json json) => Word(
  id: json['id'] as String,
  meaning: json['meaning'] as String,
  bookId: json['bookId'] as String,
  sentence: json['sentence'] as String,
  box: json['box'] as int? ?? 1,
  dueOn: DateTime.parse(json['dueOn'] as String),
  addedAt: DateTime.parse(json['addedAt'] as String),
);

Json wordToJson(Word w) => {
  'id': w.id,
  'meaning': w.meaning,
  'bookId': w.bookId,
  'sentence': w.sentence,
  'box': w.box,
  'dueOn': w.dueOn.toIso8601String(),
  'addedAt': w.addedAt.toIso8601String(),
};

ReadingDay dayFromJson(Json json) => ReadingDay(
  date: DateTime.parse(json['date'] as String),
  seconds: json['seconds'] as int,
  words: json['words'] as int? ?? 0,
);

Json dayToJson(ReadingDay d) => {
  'id': d.id,
  'date': d.date.toIso8601String(),
  'seconds': d.seconds,
  'words': d.words,
};
