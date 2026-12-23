import 'package:cinelog/core/core.dart';

import 'film.dart';
import 'viewing.dart';

class Member extends Entity {
  const Member({
    required this.id,
    required this.name,
    required this.bio,
    this.isFollowed = false,
  });

  @override
  final String id;
  final String name;
  final String bio;
  final bool isFollowed;

  Member toggledFollow() =>
      Member(id: id, name: name, bio: bio, isFollowed: !isFollowed);

  @override
  List<Object?> get props => [id, name, bio, isFollowed];
}

/// Another member's rating, with an optional text.
class MemberReview extends Entity {
  const MemberReview({
    required this.id,
    required this.memberId,
    required this.filmId,
    required this.stars,
    required this.at,
    this.text = '',
    this.hasSpoilers = false,
    this.likes = 0,
    this.likedByMe = false,
  });

  @override
  final String id;
  final String memberId;
  final String filmId;
  final double stars;
  final DateTime at;
  final String text;
  final bool hasSpoilers;
  final int likes;
  final bool likedByMe;

  MemberReview toggledLike() => MemberReview(
    id: id,
    memberId: memberId,
    filmId: filmId,
    stars: stars,
    at: at,
    text: text,
    hasSpoilers: hasSpoilers,
    likes: likes + (likedByMe ? -1 : 1),
    likedByMe: !likedByMe,
  );

  @override
  List<Object?> get props => [
    id,
    memberId,
    filmId,
    stars,
    at,
    text,
    hasSpoilers,
    likes,
    likedByMe,
  ];
}

/// How alike two people rate, from 0 to 1. Null below three shared films,
/// because fewer say nothing.
double? tasteMatch(Diary mine, List<MemberReview> reviews, String memberId) {
  final gaps = [
    for (final r in reviews)
      if (r.memberId == memberId)
        if (mine.starsFor(r.filmId) case final stars?) (stars - r.stars).abs(),
  ];
  if (gaps.length < 3) return null;
  final average = gaps.reduce((a, b) => a + b) / gaps.length;
  // The largest possible gap is 4.5 stars; half of it already means no match.
  return (1 - average / 2.25).clamp(0.0, 1.0);
}

enum ActivityKind { outNow, comingSoon, onWatchlist, sameFilm }

class Activity extends Equatable {
  const Activity({
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
    required this.filmId,
  });

  final ActivityKind kind;
  final DateTime at;
  final String title;
  final String body;
  final String filmId;

  @override
  List<Object?> get props => [kind, at, title, body, filmId];
}

/// The inbox: releases on the watchlist, and followed members rating films the
/// user wants to see or has seen. Newest first, limited to the last 30 days.
List<Activity> buildActivity({
  required List<Film> films,
  required Diary diary,
  required List<Member> members,
  required List<MemberReview> reviews,
  required DateTime now,
}) {
  final byId = {for (final f in films) f.id: f};
  final followed = {
    for (final m in members)
      if (m.isFollowed) m.id: m.name,
  };
  final items = <Activity>[];
  for (final f in films.where((f) => f.onWatchlist)) {
    final days = f.releasedOn.dateOnly.difference(now.dateOnly).inDays;
    if (days > 0 && days <= 14) {
      items.add(
        Activity(
          kind: ActivityKind.comingSoon,
          at: now,
          title: '${f.title} opens in $days ${days == 1 ? 'day' : 'days'}',
          body: 'On your watchlist',
          filmId: f.id,
        ),
      );
    } else if (days <= 0 && days >= -30) {
      items.add(
        Activity(
          kind: ActivityKind.outNow,
          at: f.releasedOn,
          title: '${f.title} is out',
          body: f.services.isEmpty
              ? 'In cinemas'
              : 'On ${f.services.join(', ')}',
          filmId: f.id,
        ),
      );
    }
  }
  for (final r in reviews) {
    final film = byId[r.filmId];
    final name = followed[r.memberId];
    if (film == null || name == null) continue;
    if (now.difference(r.at) > const Duration(days: 30)) continue;
    final mine = diary.starsFor(r.filmId);
    if (!film.onWatchlist && mine == null) continue;
    items.add(
      Activity(
        kind: mine == null ? ActivityKind.onWatchlist : ActivityKind.sameFilm,
        at: r.at,
        title: '$name gave ${film.title} ${starsLabel(r.stars)} stars',
        body: mine == null
            ? 'On your watchlist'
            : 'You gave it ${starsLabel(mine)}',
        filmId: film.id,
      ),
    );
  }
  return items..sort((a, b) => b.at.compareTo(a.at));
}
