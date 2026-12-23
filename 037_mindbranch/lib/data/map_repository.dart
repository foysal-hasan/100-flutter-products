import 'package:mindbranch/core/core.dart';

import '../domain/library.dart';
import '../domain/map_layout.dart';
import '../domain/mind_map.dart';

CrudRepository<MindMap> mapRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/maps',
  fromJson: mapFromJson,
  toJson: mapToJson,
);

CrudRepository<MapFolder> folderRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/folders',
  fromJson: (json) => MapFolder(
    id: json['id'] as String,
    name: json['name'] as String,
    color: json['color'] as int,
  ),
  toJson: (f) => {'id': f.id, 'name': f.name, 'color': f.color},
);

CrudRepository<MapVersion> versionRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/versions',
  fromJson: (json) => MapVersion(
    id: json['id'] as String,
    label: json['label'] as String,
    savedAt: DateTime.parse(json['savedAt'] as String),
    map: mapFromJson(json['map'] as Json),
  ),
  toJson: versionToJson,
);

Json versionToJson(MapVersion v) => {
  'id': v.id,
  'label': v.label,
  'savedAt': v.savedAt.toIso8601String(),
  'map': mapToJson(v.map),
};

CrudRepository<MapTemplate> templateRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/templates',
  fromJson: (json) => MapTemplate(
    id: json['id'] as String,
    title: json['title'] as String,
    outline: json['outline'] as String,
  ),
  toJson: (t) => {'id': t.id, 'title': t.title, 'outline': t.outline},
);

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

MindMap mapFromJson(Json json) => MindMap(
  id: json['id'] as String,
  title: json['title'] as String,
  createdAt: _date(json['createdAt'] ?? json['updatedAt'])!,
  updatedAt: _date(json['updatedAt'])!,
  layout: MapLayout.values.asNameMap()[json['layout']] ?? MapLayout.compact,
  folderId: json['folderId'] as String? ?? '',
  favourite: json['favourite'] as bool? ?? false,
  deletedAt: _date(json['deletedAt']),
  nodes: [
    for (final n in (json['nodes'] as List<dynamic>).cast<Json>())
      MindNode(
        id: n['id'] as String,
        text: n['text'] as String,
        x: (n['x'] as num).toDouble(),
        y: (n['y'] as num).toDouble(),
        color: n['color'] as int,
        notes: n['notes'] as String? ?? '',
        marker: Marker.values.asNameMap()[n['marker']] ?? Marker.none,
        status: TaskStatus.values.asNameMap()[n['status']] ?? TaskStatus.none,
        due: _date(n['due']),
        linkedMapId: n['linkedMapId'] as String? ?? '',
        collapsed: n['collapsed'] as bool? ?? false,
      ),
  ],
  links: [
    for (final l in (json['links'] as List<dynamic>).cast<Json>())
      (from: l['from'] as String, to: l['to'] as String),
  ],
);

Json mapToJson(MindMap map) => {
  'id': map.id,
  'title': map.title,
  'createdAt': map.createdAt.toIso8601String(),
  'updatedAt': map.updatedAt.toIso8601String(),
  'layout': map.layout.name,
  'folderId': map.folderId,
  'favourite': map.favourite,
  'deletedAt': map.deletedAt?.toIso8601String(),
  'nodes': [
    for (final n in map.nodes)
      {
        'id': n.id,
        'text': n.text,
        'x': n.x,
        'y': n.y,
        'color': n.color,
        'notes': n.notes,
        'marker': n.marker.name,
        'status': n.status.name,
        'due': n.due?.toIso8601String(),
        'linkedMapId': n.linkedMapId,
        'collapsed': n.collapsed,
      },
  ],
  'links': [
    for (final l in map.links) {'from': l.from, 'to': l.to},
  ],
};
