import 'package:comicverse/core/core.dart';

import '../domain/library.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);

abstract final class SeriesMapper {
  static Series fromJson(Json json) => Series(
    id: json['id'] as String,
    title: json['title'] as String,
    writer: json['writer'] as String,
    artist: json['artist'] as String,
    publisher: json['publisher'] as String,
    genre: json['genre'] as String,
    synopsis: json['synopsis'] as String,
    color: (json['color'] as num).toInt(),
    issueCount: (json['issueCount'] as num).toInt(),
    priceCents: (json['priceCents'] as num).toInt(),
    nextRelease: _date(json['nextRelease']),
    cadenceDays: (json['cadenceDays'] as num).toInt(),
    keyIssues: (json['keyIssues'] as Json).map(
      (issue, reason) => MapEntry(int.parse(issue), reason as String),
    ),
    onPullList: json['onPullList'] as bool? ?? false,
  );

  static Json toJson(Series s) => {
    'id': s.id,
    'title': s.title,
    'writer': s.writer,
    'artist': s.artist,
    'publisher': s.publisher,
    'genre': s.genre,
    'synopsis': s.synopsis,
    'color': s.color,
    'issueCount': s.issueCount,
    'priceCents': s.priceCents,
    'nextRelease': s.nextRelease.toIso8601String(),
    'cadenceDays': s.cadenceDays,
    'keyIssues': s.keyIssues.map((issue, why) => MapEntry('$issue', why)),
    'onPullList': s.onPullList,
  };
}

abstract final class CopyMapper {
  static Copy fromJson(Json json) => Copy(
    id: json['id'] as String,
    ref: IssueRef(json['seriesId'] as String, (json['issue'] as num).toInt()),
    grade: Grade.values.byName(json['grade'] as String),
    paidCents: (json['paidCents'] as num).toInt(),
    acquired: _date(json['acquired']),
    boxId: json['boxId'] as String?,
    variant: json['variant'] as String? ?? 'Standard',
    isSigned: json['isSigned'] as bool? ?? false,
    notes: json['notes'] as String? ?? '',
  );

  static Json toJson(Copy c) => {
    'id': c.id,
    'seriesId': c.ref.seriesId,
    'issue': c.ref.issue,
    'grade': c.grade.name,
    'paidCents': c.paidCents,
    'acquired': c.acquired.toIso8601String(),
    'boxId': c.boxId,
    'variant': c.variant,
    'isSigned': c.isSigned,
    'notes': c.notes,
  };
}

abstract final class RecordMapper {
  static ReadingRecord fromJson(Json json) => ReadingRecord(
    ref: IssueRef.parse(json['id'] as String),
    page: (json['page'] as num).toInt(),
    updatedAt: _date(json['updatedAt']),
    finishedAt: json['finishedAt'] == null ? null : _date(json['finishedAt']),
    rating: (json['rating'] as num?)?.toInt() ?? 0,
    note: json['note'] as String? ?? '',
  );

  static Json toJson(ReadingRecord r) => {
    'id': r.id,
    'page': r.page,
    'updatedAt': r.updatedAt.toIso8601String(),
    'finishedAt': r.finishedAt?.toIso8601String(),
    'rating': r.rating,
    'note': r.note,
  };
}

abstract final class BoxMapper {
  static StorageBox fromJson(Json json) => StorageBox(
    id: json['id'] as String,
    name: json['name'] as String,
    location: json['location'] as String,
    capacity: (json['capacity'] as num).toInt(),
  );

  static Json toJson(StorageBox b) => {
    'id': b.id,
    'name': b.name,
    'location': b.location,
    'capacity': b.capacity,
  };
}

abstract final class ListMapper {
  static ReadingList fromJson(Json json) => ReadingList(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String,
    issues: (json['issues'] as List<dynamic>)
        .map((key) => IssueRef.parse(key as String))
        .toList(),
  );

  static Json toJson(ReadingList l) => {
    'id': l.id,
    'name': l.name,
    'description': l.description,
    'issues': [for (final ref in l.issues) ref.key],
  };
}

abstract final class OrderMapper {
  static PullOrder fromJson(Json json) => PullOrder(
    ref: IssueRef.parse(json['id'] as String),
    isPickedUp: json['isPickedUp'] as bool,
    resolvedAt: _date(json['resolvedAt']),
    copyId: json['copyId'] as String?,
  );

  static Json toJson(PullOrder o) => {
    'id': o.id,
    'isPickedUp': o.isPickedUp,
    'resolvedAt': o.resolvedAt.toIso8601String(),
    'copyId': o.copyId,
  };
}
