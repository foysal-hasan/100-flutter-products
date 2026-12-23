import 'package:museo/core/core.dart';

import '../domain/building.dart';
import '../domain/museum.dart';
import '../domain/tour.dart';

DateTime _date(Object? v) => DateTime.parse(v as String);
List<String> _strings(Object? v) => (v as List<dynamic>).cast<String>();

RestRepository<Exhibition> exhibitionRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/exhibitions',
      fromJson: (json) => Exhibition(
        id: json['id'] as String,
        title: json['title'] as String,
        intro: json['intro'] as String,
        essay: json['essay'] as String,
        curator: json['curator'] as String,
        roomId: json['roomId'] as String,
        opens: _date(json['opens']),
        closes: _date(json['closes']),
        ticketed: json['ticketed'] as bool,
      ),
      toJson: (e) => {
        'id': e.id,
        'title': e.title,
        'intro': e.intro,
        'essay': e.essay,
        'curator': e.curator,
        'roomId': e.roomId,
        'opens': e.opens.toIso8601String(),
        'closes': e.closes.toIso8601String(),
        'ticketed': e.ticketed,
      },
    );

RestRepository<Artist> artistRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/artists',
  fromJson: (json) => Artist(
    id: json['id'] as String,
    name: json['name'] as String,
    born: json['born'] as int,
    died: json['died'] as int?,
    place: json['place'] as String,
    bio: json['bio'] as String,
  ),
  toJson: (a) => {
    'id': a.id,
    'name': a.name,
    'born': a.born,
    'died': a.died,
    'place': a.place,
    'bio': a.bio,
  },
);

RestRepository<Artwork> artworkRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/artworks',
  fromJson: (json) => Artwork(
    id: json['id'] as String,
    stop: json['stop'] as int,
    exhibitionId: json['exhibitionId'] as String,
    roomId: json['roomId'] as String,
    title: json['title'] as String,
    artistId: json['artistId'] as String,
    artist: json['artist'] as String,
    year: json['year'] as int,
    medium: Medium.values.byName(json['medium'] as String),
    material: json['material'] as String,
    size: json['size'] as String,
    story: json['story'] as String,
    style: ArtStyle.values.byName(json['style'] as String),
    color: json['color'] as int,
    audioSeconds: json['audioSeconds'] as int,
  ),
  toJson: (a) => {
    'id': a.id,
    'stop': a.stop,
    'exhibitionId': a.exhibitionId,
    'roomId': a.roomId,
    'title': a.title,
    'artistId': a.artistId,
    'artist': a.artist,
    'year': a.year,
    'medium': a.medium.name,
    'material': a.material,
    'size': a.size,
    'story': a.story,
    'style': a.style.name,
    'color': a.color,
    'audioSeconds': a.audioSeconds,
  },
);

RestRepository<Room> roomRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/rooms',
  fromJson: (json) {
    final r = (json['rect'] as List<dynamic>)
        .map((v) => (v as num).toDouble())
        .toList();
    return Room(
      id: json['id'] as String,
      name: json['name'] as String,
      floor: json['floor'] as int,
      kind: RoomKind.values.byName(json['kind'] as String),
      rect: Rect.fromLTWH(r[0], r[1], r[2], r[3]),
      doors: _strings(json['doors']),
    );
  },
  toJson: (r) => {
    'id': r.id,
    'name': r.name,
    'floor': r.floor,
    'kind': r.kind.name,
    'rect': [r.rect.left, r.rect.top, r.rect.width, r.rect.height],
    'doors': r.doors,
  },
);

RestRepository<Tour> tourRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/tours',
  fromJson: (json) => Tour(
    id: json['id'] as String,
    title: json['title'] as String,
    about: json['about'] as String,
    stops: _strings(json['stops']),
    mine: json['mine'] as bool,
  ),
  toJson: (t) => {
    'id': t.id,
    'title': t.title,
    'about': t.about,
    'stops': t.stops,
    'mine': t.mine,
  },
);
