import 'package:scanvault/core/core.dart';

import '../domain/document.dart';
import '../domain/folder.dart';
import '../domain/geometry.dart';
import '../domain/signature.dart';

List<double> _doubles(Object? value) =>
    (value as List<dynamic>).map((v) => (v as num).toDouble()).toList();

DateTime? _optionalDate(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

/// Strokes travel as flat `[x, y, x, y]` lists.
List<List<Point>> _strokesFromJson(Object? value) => [
  for (final stroke in (value as List<dynamic>).map(_doubles))
    [
      for (var i = 0; i + 1 < stroke.length; i += 2)
        (x: stroke[i], y: stroke[i + 1]),
    ],
];

List<List<double>> _strokesToJson(List<List<Point>> strokes) => [
  for (final stroke in strokes)
    [
      for (final p in stroke) ...[p.x, p.y],
    ],
];

Folder folderFromJson(Json json) => Folder(
  id: json['id'] as String,
  name: json['name'] as String,
  colorValue: (json['colorValue'] as num).toInt(),
  parentId: json['parentId'] as String?,
);

Json folderToJson(Folder folder) => {
  'id': folder.id,
  'name': folder.name,
  'colorValue': folder.colorValue,
  'parentId': folder.parentId,
};

DocPage pageFromJson(Json json) => DocPage(
  lines: (json['lines'] as List<dynamic>).cast<String>(),
  filter: PageFilter.values.byName(json['filter'] as String),
  quarterTurns: (json['quarterTurns'] as num).toInt(),
  crop: Quad.fromList(_doubles(json['crop'])),
  stamps: [
    for (final stamp in (json['stamps'] as List<dynamic>).cast<Json>())
      Stamp(
        strokes: _strokesFromJson(stamp['strokes']),
        colorValue: (stamp['colorValue'] as num).toInt(),
        center: (
          x: (stamp['x'] as num).toDouble(),
          y: (stamp['y'] as num).toDouble(),
        ),
        width: (stamp['width'] as num).toDouble(),
      ),
  ],
);

Json pageToJson(DocPage page) => {
  'lines': page.lines,
  'filter': page.filter.name,
  'quarterTurns': page.quarterTurns,
  'crop': page.crop.toList(),
  'stamps': [
    for (final stamp in page.stamps)
      {
        'strokes': _strokesToJson(stamp.strokes),
        'colorValue': stamp.colorValue,
        'x': stamp.center.x,
        'y': stamp.center.y,
        'width': stamp.width,
      },
  ],
};

ScanDocument documentFromJson(Json json) => ScanDocument(
  id: json['id'] as String,
  title: json['title'] as String,
  folderId: json['folderId'] as String,
  kind: DocumentKind.values.byName(json['kind'] as String),
  pages: (json['pages'] as List<dynamic>)
      .cast<Json>()
      .map(pageFromJson)
      .toList(),
  tags: (json['tags'] as List<dynamic>).cast<String>(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  amountCents: (json['amountCents'] as num?)?.toInt(),
  expiresOn: _optionalDate(json['expiresOn']),
  isStarred: json['isStarred'] as bool,
  isLocked: json['isLocked'] as bool,
  deletedAt: _optionalDate(json['deletedAt']),
);

Json documentToJson(ScanDocument document) => {
  'id': document.id,
  'title': document.title,
  'folderId': document.folderId,
  'kind': document.kind.name,
  'pages': document.pages.map(pageToJson).toList(),
  'tags': document.tags,
  'createdAt': document.createdAt.toIso8601String(),
  'amountCents': document.amountCents,
  'expiresOn': document.expiresOn?.toIso8601String(),
  'isStarred': document.isStarred,
  'isLocked': document.isLocked,
  'deletedAt': document.deletedAt?.toIso8601String(),
};

Signature signatureFromJson(Json json) => Signature(
  id: json['id'] as String,
  name: json['name'] as String,
  strokes: _strokesFromJson(json['strokes']),
  colorValue: (json['colorValue'] as num).toInt(),
);

Json signatureToJson(Signature signature) => {
  'id': signature.id,
  'name': signature.name,
  'strokes': _strokesToJson(signature.strokes),
  'colorValue': signature.colorValue,
};
