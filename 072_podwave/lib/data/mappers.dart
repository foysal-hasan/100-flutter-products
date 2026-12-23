import 'package:podwave/core/core.dart';

import '../domain/library.dart';
import '../domain/listening.dart';
import '../domain/podcast.dart';
import '../domain/smart_playlist.dart';

Duration _seconds(Object? value) => Duration(seconds: (value! as num).toInt());

Show showFromJson(Json json) => Show(
  id: json['id'] as String,
  title: json['title'] as String,
  host: json['host'] as String,
  topic: json['topic'] as String,
  about: json['about'] as String,
  colorValue: (json['color'] as num).toInt(),
  isSubscribed: json['isSubscribed'] as bool? ?? false,
  motif: json['motif'] as String? ?? '',
  schedule: json['schedule'] as String? ?? '',
  followers: json['followers'] as int? ?? 0,
);

Json showToJson(Show s) => {
  'id': s.id,
  'title': s.title,
  'host': s.host,
  'topic': s.topic,
  'about': s.about,
  'color': s.colorValue,
  'isSubscribed': s.isSubscribed,
  'motif': s.motif,
  'schedule': s.schedule,
  'followers': s.followers,
};

Episode episodeFromJson(Json json) => Episode(
  id: json['id'] as String,
  showId: json['showId'] as String,
  title: json['title'] as String,
  notes: json['notes'] as String,
  duration: _seconds(json['seconds']),
  publishedAt: DateTime.parse(json['publishedAt'] as String),
  number: json['number'] as int? ?? 0,
  chapters: [
    for (final c
        in (json['chapters'] as List<dynamic>? ?? const []).cast<Json>())
      Chapter(c['title'] as String, _seconds(c['start'])),
  ],
);

Json episodeToJson(Episode e) => {
  'id': e.id,
  'showId': e.showId,
  'title': e.title,
  'notes': e.notes,
  'seconds': e.duration.inSeconds,
  'publishedAt': e.publishedAt.toIso8601String(),
  'number': e.number,
  'chapters': [
    for (final c in e.chapters) {'title': c.title, 'start': c.start.inSeconds},
  ],
};

ShowSettings showSettingsFromJson(Json json) => ShowSettings(
  id: json['id'] as String,
  speed: (json['speed'] as num?)?.toDouble(),
  introSkip: json['introSkip'] as int? ?? 0,
  outroSkip: json['outroSkip'] as int? ?? 0,
  autoQueue: json['autoQueue'] as bool? ?? false,
);

Json showSettingsToJson(ShowSettings s) => {
  'id': s.id,
  'speed': s.speed,
  'introSkip': s.introSkip,
  'outroSkip': s.outroSkip,
  'autoQueue': s.autoQueue,
};

EpisodeState episodeStateFromJson(Json json) => EpisodeState(
  id: json['id'] as String,
  position: _seconds(json['position'] ?? 0),
  isPlayed: json['isPlayed'] as bool? ?? false,
  isStarred: json['isStarred'] as bool? ?? false,
  isDownloaded: json['isDownloaded'] as bool? ?? false,
  isArchived: json['isArchived'] as bool? ?? false,
  lastPlayedAt: json['lastPlayedAt'] == null
      ? null
      : DateTime.parse(json['lastPlayedAt'] as String),
);

Json episodeStateToJson(EpisodeState s) => {
  'id': s.id,
  'position': s.position.inSeconds,
  'isPlayed': s.isPlayed,
  'isStarred': s.isStarred,
  'isDownloaded': s.isDownloaded,
  'isArchived': s.isArchived,
  'lastPlayedAt': s.lastPlayedAt?.toIso8601String(),
};

ListenSession sessionFromJson(Json json) => ListenSession(
  id: json['id'] as String,
  episodeId: json['episodeId'] as String,
  day: DateTime.parse(json['day'] as String),
  listened: _seconds(json['listened']),
  covered: _seconds(json['covered']),
);

Json sessionToJson(ListenSession s) => {
  'id': s.id,
  'episodeId': s.episodeId,
  'day': s.day.toIso8601String(),
  'listened': s.listened.inSeconds,
  'covered': s.covered.inSeconds,
};

Bookmark bookmarkFromJson(Json json) => Bookmark(
  id: json['id'] as String,
  episodeId: json['episodeId'] as String,
  position: _seconds(json['position']),
  note: json['note'] as String? ?? '',
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Json bookmarkToJson(Bookmark b) => {
  'id': b.id,
  'episodeId': b.episodeId,
  'position': b.position.inSeconds,
  'note': b.note,
  'createdAt': b.createdAt.toIso8601String(),
};

SmartPlaylist playlistFromJson(Json json) => SmartPlaylist(
  id: json['id'] as String,
  name: json['name'] as String,
  unplayedOnly: json['unplayedOnly'] as bool? ?? true,
  starredOnly: json['starredOnly'] as bool? ?? false,
  downloadedOnly: json['downloadedOnly'] as bool? ?? false,
  maxMinutes: json['maxMinutes'] as int?,
  withinDays: json['withinDays'] as int?,
  showIds: (json['showIds'] as List<dynamic>? ?? const [])
      .cast<String>()
      .toSet(),
  sort: EpisodeSort.values.byName(json['sort'] as String? ?? 'newest'),
);

Json playlistToJson(SmartPlaylist p) => {
  'id': p.id,
  'name': p.name,
  'unplayedOnly': p.unplayedOnly,
  'starredOnly': p.starredOnly,
  'downloadedOnly': p.downloadedOnly,
  'maxMinutes': p.maxMinutes,
  'withinDays': p.withinDays,
  'showIds': p.showIds.toList(),
  'sort': p.sort.name,
};
