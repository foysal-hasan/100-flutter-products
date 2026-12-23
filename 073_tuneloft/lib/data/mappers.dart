import 'package:tuneloft/core/core.dart';

import '../domain/listening.dart';
import '../domain/music.dart';
import '../domain/playlist.dart';

Track trackFromJson(Json json) => Track(
  id: json['id'] as String,
  title: json['title'] as String,
  artist: json['artist'] as String,
  artistId: json['artistId'] as String? ?? '',
  album: json['album'] as String,
  albumId: json['albumId'] as String? ?? '',
  number: json['number'] as int? ?? 0,
  genre: json['genre'] as String? ?? '',
  colorValue: (json['color'] as num).toInt(),
  motif: json['motif'] as String? ?? '',
  duration: Duration(seconds: (json['seconds'] as num).toInt()),
  bpm: json['bpm'] as int? ?? 100,
  energy: (json['energy'] as num? ?? .5).toDouble(),
  lyrics: [
    for (final line
        in (json['lyrics'] as List<dynamic>? ?? const []).cast<Json>())
      LyricLine(
        Duration(milliseconds: line['ms'] as int),
        line['text'] as String,
      ),
  ],
  isLiked: json['isLiked'] as bool? ?? false,
);

Json trackToJson(Track t) => {
  'id': t.id,
  'title': t.title,
  'artist': t.artist,
  'artistId': t.artistId,
  'album': t.album,
  'albumId': t.albumId,
  'number': t.number,
  'genre': t.genre,
  'color': t.colorValue,
  'motif': t.motif,
  'seconds': t.duration.inSeconds,
  'bpm': t.bpm,
  'energy': t.energy,
  'lyrics': [
    for (final line in t.lyrics)
      {'ms': line.at.inMilliseconds, 'text': line.text},
  ],
  'isLiked': t.isLiked,
};

Album albumFromJson(Json json) => Album(
  id: json['id'] as String,
  title: json['title'] as String,
  artistId: json['artistId'] as String,
  artist: json['artist'] as String,
  genre: json['genre'] as String,
  releasedAt: DateTime.parse(json['releasedAt'] as String),
  colorValue: (json['color'] as num).toInt(),
  motif: json['motif'] as String,
  note: json['note'] as String? ?? '',
  isSaved: json['isSaved'] as bool? ?? false,
);

Json albumToJson(Album a) => {
  'id': a.id,
  'title': a.title,
  'artistId': a.artistId,
  'artist': a.artist,
  'genre': a.genre,
  'releasedAt': a.releasedAt.toIso8601String(),
  'color': a.colorValue,
  'motif': a.motif,
  'note': a.note,
  'isSaved': a.isSaved,
};

Artist artistFromJson(Json json) => Artist(
  id: json['id'] as String,
  name: json['name'] as String,
  genre: json['genre'] as String,
  bio: json['bio'] as String,
  home: json['home'] as String,
  listeners: json['listeners'] as int,
  colorValue: (json['color'] as num).toInt(),
  isFollowed: json['isFollowed'] as bool? ?? false,
);

Json artistToJson(Artist a) => {
  'id': a.id,
  'name': a.name,
  'genre': a.genre,
  'bio': a.bio,
  'home': a.home,
  'listeners': a.listeners,
  'color': a.colorValue,
  'isFollowed': a.isFollowed,
};

Playlist playlistFromJson(Json json) => Playlist(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String? ?? '',
  trackIds: (json['trackIds'] as List<dynamic>).cast<String>(),
);

Json playlistToJson(Playlist p) => {
  'id': p.id,
  'name': p.name,
  'description': p.description,
  'trackIds': p.trackIds,
};

Play playFromJson(Json json) => Play(
  id: json['id'] as String,
  trackId: json['trackId'] as String,
  at: DateTime.parse(json['at'] as String),
);

Json playToJson(Play p) => {
  'id': p.id,
  'trackId': p.trackId,
  'at': p.at.toIso8601String(),
};
