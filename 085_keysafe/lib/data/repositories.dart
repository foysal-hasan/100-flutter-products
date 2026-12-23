import 'package:keysafe/core/core.dart';

import '../domain/access_event.dart';
import '../domain/item.dart';

DateTime? _date(Object? json) =>
    json == null ? null : DateTime.parse(json as String);

RestRepository<VaultItem> itemRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/items',
  fromJson: (j) => VaultItem(
    id: j['id'] as String,
    title: j['title'] as String,
    kind: ItemKind.values.byName(j['kind'] as String),
    fields: {
      for (final MapEntry(:key, :value) in (j['fields'] as Json).entries)
        FieldKey.values.byName(key): value as String,
    },
    updatedAt: _date(j['updatedAt'])!,
    passwordChangedAt: _date(j['passwordChangedAt'])!,
    folderId: j['folderId'] as String?,
    isFavourite: j['isFavourite'] as bool,
    isIgnored: j['isIgnored'] as bool,
    history: [
      for (final h in (j['history'] as List<dynamic>).cast<Json>())
        PastPassword(h['value'] as String, _date(h['replacedAt'])!),
    ],
    deletedAt: _date(j['deletedAt']),
  ),
  toJson: (i) => {
    'id': i.id,
    'title': i.title,
    'kind': i.kind.name,
    'fields': {
      for (final MapEntry(:key, :value) in i.fields.entries) key.name: value,
    },
    'updatedAt': i.updatedAt.toIso8601String(),
    'passwordChangedAt': i.passwordChangedAt.toIso8601String(),
    'folderId': i.folderId,
    'isFavourite': i.isFavourite,
    'isIgnored': i.isIgnored,
    'history': [
      for (final h in i.history)
        {'value': h.value, 'replacedAt': h.replacedAt.toIso8601String()},
    ],
    'deletedAt': i.deletedAt?.toIso8601String(),
  },
);

RestRepository<Folder> folderRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/folders',
  fromJson: (j) => Folder(
    id: j['id'] as String,
    name: j['name'] as String,
    color: (j['color'] as num).toInt(),
  ),
  toJson: (f) => {'id': f.id, 'name': f.name, 'color': f.color},
);

RestRepository<AccessEvent> eventRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/events',
  fromJson: (j) => AccessEvent(
    id: j['id'] as String,
    at: _date(j['at'])!,
    action: AccessAction.values.byName(j['action'] as String),
    title: j['title'] as String,
    itemId: j['itemId'] as String?,
    detail: j['detail'] as String,
  ),
  toJson: (e) => {
    'id': e.id,
    'at': e.at.toIso8601String(),
    'action': e.action.name,
    'title': e.title,
    'itemId': e.itemId,
    'detail': e.detail,
  },
);
