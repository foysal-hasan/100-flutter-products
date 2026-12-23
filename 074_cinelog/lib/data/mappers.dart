import 'package:cinelog/core/core.dart';

import '../domain/community.dart';
import '../domain/film.dart';
import '../domain/film_list.dart';
import '../domain/viewing.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

Film filmFromJson(Json json) => Film(
  id: json['id'] as String,
  title: json['title'] as String,
  director: json['director'] as String,
  releasedOn: DateTime.parse(json['releasedOn'] as String),
  minutes: (json['minutes'] as num).toInt(),
  genre: Genre.values.byName(json['genre'] as String),
  synopsis: json['synopsis'] as String,
  tagline: json['tagline'] as String? ?? '',
  motif: json['motif'] as String? ?? '',
  colorValue: (json['color'] as num? ?? 0xFF3E5C76).toInt(),
  cast: [
    for (final c in (json['cast'] as List<dynamic>? ?? const []).cast<Json>())
      CastMember(c['name'] as String, c['role'] as String),
  ],
  services: (json['services'] as List<dynamic>? ?? const []).cast<String>(),
  communityStars: (json['communityStars'] as num? ?? 0).toDouble(),
  isFavourite: json['isFavourite'] as bool? ?? false,
  watchlistedAt: _date(json['watchlistedAt']),
);

Json filmToJson(Film f) => {
  'id': f.id,
  'title': f.title,
  'director': f.director,
  'releasedOn': f.releasedOn.toIso8601String(),
  'minutes': f.minutes,
  'genre': f.genre.name,
  'synopsis': f.synopsis,
  'tagline': f.tagline,
  'motif': f.motif,
  'color': f.colorValue,
  'cast': [
    for (final c in f.cast) {'name': c.name, 'role': c.role},
  ],
  'services': f.services,
  'communityStars': f.communityStars,
  'isFavourite': f.isFavourite,
  'watchlistedAt': f.watchlistedAt?.toIso8601String(),
};

Viewing viewingFromJson(Json json) => Viewing(
  id: json['id'] as String,
  filmId: json['filmId'] as String,
  on: DateTime.parse(json['on'] as String),
  stars: (json['stars'] as num).toDouble(),
  review: json['review'] as String? ?? '',
  hasSpoilers: json['hasSpoilers'] as bool? ?? false,
  venue: Venue.values.byName(json['venue'] as String? ?? 'home'),
  companions: json['companions'] as String? ?? '',
  tags: (json['tags'] as List<dynamic>? ?? const []).cast<String>(),
);

Json viewingToJson(Viewing v) => {
  'id': v.id,
  'filmId': v.filmId,
  'on': v.on.toIso8601String(),
  'stars': v.stars,
  'review': v.review,
  'hasSpoilers': v.hasSpoilers,
  'venue': v.venue.name,
  'companions': v.companions,
  'tags': v.tags,
};

FilmList listFromJson(Json json) => FilmList(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String? ?? '',
  filmIds: (json['filmIds'] as List<dynamic>).cast<String>(),
  isRanked: json['isRanked'] as bool? ?? false,
);

Json listToJson(FilmList l) => {
  'id': l.id,
  'name': l.name,
  'description': l.description,
  'filmIds': l.filmIds,
  'isRanked': l.isRanked,
};

Member memberFromJson(Json json) => Member(
  id: json['id'] as String,
  name: json['name'] as String,
  bio: json['bio'] as String,
  isFollowed: json['isFollowed'] as bool? ?? false,
);

Json memberToJson(Member m) => {
  'id': m.id,
  'name': m.name,
  'bio': m.bio,
  'isFollowed': m.isFollowed,
};

MemberReview reviewFromJson(Json json) => MemberReview(
  id: json['id'] as String,
  memberId: json['memberId'] as String,
  filmId: json['filmId'] as String,
  stars: (json['stars'] as num).toDouble(),
  at: DateTime.parse(json['at'] as String),
  text: json['text'] as String? ?? '',
  hasSpoilers: json['hasSpoilers'] as bool? ?? false,
  likes: json['likes'] as int? ?? 0,
  likedByMe: json['likedByMe'] as bool? ?? false,
);

Json reviewToJson(MemberReview r) => {
  'id': r.id,
  'memberId': r.memberId,
  'filmId': r.filmId,
  'stars': r.stars,
  'at': r.at.toIso8601String(),
  'text': r.text,
  'hasSpoilers': r.hasSpoilers,
  'likes': r.likes,
  'likedByMe': r.likedByMe,
};
