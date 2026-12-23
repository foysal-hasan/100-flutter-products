import 'package:amora/core/core.dart';

import 'compatibility.dart';
import 'own_profile.dart';
import 'profile.dart';

/// Who the user wants to see.
class Preferences extends Equatable {
  const Preferences({
    this.minAge = 26,
    this.maxAge = 45,
    this.maxDistanceKm = 40,
    this.genders = const {Gender.woman, Gender.man, Gender.nonbinary},
    this.intentions = const {
      Intention.longTerm,
      Intention.openToSee,
      Intention.slowly,
    },
    this.needsSharedInterest = false,
    this.onlyVerified = false,
  });

  final int minAge;
  final int maxAge;
  final int maxDistanceKm;
  final Set<Gender> genders;
  final Set<Intention> intentions;
  final bool needsSharedInterest;
  final bool onlyVerified;

  bool accepts(Profile p, OwnProfile me) =>
      p.age >= minimumAge &&
      p.age >= minAge &&
      p.age <= maxAge &&
      p.distanceKm <= maxDistanceKm &&
      genders.contains(p.gender) &&
      intentions.contains(p.intention) &&
      (!onlyVerified || p.isVerified) &&
      (!needsSharedInterest || p.interests.any(me.interests.contains));

  Preferences copyWith({
    int? minAge,
    int? maxAge,
    int? maxDistanceKm,
    Set<Gender>? genders,
    Set<Intention>? intentions,
    bool? needsSharedInterest,
    bool? onlyVerified,
  }) => Preferences(
    minAge: minAge ?? this.minAge,
    maxAge: maxAge ?? this.maxAge,
    maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
    genders: genders ?? this.genders,
    intentions: intentions ?? this.intentions,
    needsSharedInterest: needsSharedInterest ?? this.needsSharedInterest,
    onlyVerified: onlyVerified ?? this.onlyVerified,
  );

  @override
  List<Object?> get props => [
    minAge,
    maxAge,
    maxDistanceKm,
    genders,
    intentions,
    needsSharedInterest,
    onlyVerified,
  ];
}

/// Undecided people who fit, best match first and then nearest.
List<Profile> deckFor(
  Iterable<Profile> all,
  Preferences preferences,
  OwnProfile me, {
  required bool Function(String id) isBlocked,
}) {
  int score(Profile p) => compatibility(me, p)?.score ?? 0;
  return all
      .where(
        (p) =>
            p.decision == Decision.none &&
            !p.isEnded &&
            !isBlocked(p.id) &&
            preferences.accepts(p, me),
      )
      .toList()
    ..sort((a, b) {
      final byScore = score(b).compareTo(score(a));
      return byScore != 0 ? byScore : a.distanceKm.compareTo(b.distanceKm);
    });
}

/// Likes are limited so that each one means something.
const dailyLikes = 8;

/// Likes left until midnight.
int likesLeft(Iterable<Profile> all, DateTime now) {
  final used = all
      .where(
        (p) =>
            p.decision == Decision.liked &&
            p.decidedAt != null &&
            p.decidedAt!.isSameDay(now),
      )
      .length;
  return (dailyLikes - used).clamp(0, dailyLikes);
}

/// People who liked the user and wait for an answer, newest first.
List<Profile> admirers(
  Iterable<Profile> all, {
  required bool Function(String id) isBlocked,
}) =>
    all
        .where(
          (p) =>
              p.likesYou &&
              p.decision == Decision.none &&
              !p.isEnded &&
              !isBlocked(p.id),
        )
        .toList()
      ..sort((a, b) => b.likedYouAt!.compareTo(a.likedYouAt!));

/// Matches ordered by their latest message or, without one, by match time.
List<Profile> matchesOf(
  Iterable<Profile> all, {
  required bool Function(String id) isBlocked,
}) {
  DateTime latest(Profile p) => p.messages.lastOrNull?.at ?? p.matchedAt!;
  return all.where((p) => p.isMatch && !isBlocked(p.id)).toList()
    ..sort((a, b) => latest(b).compareTo(latest(a)));
}
