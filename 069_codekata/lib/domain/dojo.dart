import 'challenge.dart';
import 'kata.dart';
import 'progress.dart';

/// Read-only snapshot joining the content with the learner's work.
class Dojo {
  Dojo({
    required this.now,
    this.challenges = const [],
    this.katas = const [],
    this.concepts = const [],
    this.snippets = const [],
    this.days = const [],
    this.sprints = const [],
    Iterable<Attempt> attempts = const [],
    Iterable<Recall> recalls = const [],
  }) : attempts = {for (final a in attempts) a.id: a},
       recalls = {for (final r in recalls) r.id: r};

  final DateTime now;
  final List<Challenge> challenges;
  final List<Kata> katas;
  final List<Concept> concepts;
  final List<Snippet> snippets;
  final List<PracticeDay> days;
  final List<SprintResult> sprints;
  final Map<String, Attempt> attempts;
  final Map<String, Recall> recalls;

  List<String> get tracks => {for (final k in katas) k.track}.toList();

  Challenge? challenge(String id) =>
      challenges.where((c) => c.id == id).firstOrNull;

  Concept? conceptFor(String topic) =>
      concepts.where((c) => c.title == topic).firstOrNull;

  bool isSolved(String challengeId) => attempts[challengeId]?.isSolved ?? false;

  int get solvedCount => challenges.where((c) => isSolved(c.id)).length;

  Challenge? get daily => dailyChallenge(challenges, attempts, now);

  /// Questions to repeat today, longest waiting first.
  List<Kata> get dueKatas =>
      katas.where((k) => recalls[k.id]?.isDue(now) ?? false).toList()
        ..sort((a, b) => recalls[a.id]!.due.compareTo(recalls[b.id]!.due));

  List<Kata> inTrack(String track) =>
      katas.where((k) => k.track == track).toList();

  int knownIn(String track) =>
      inTrack(track).where((k) => recalls[k.id]?.isKnown ?? false).length;

  /// Questions for a round: never seen first, then the least known.
  List<Kata> round(Iterable<Kata> pool, {int count = 5}) {
    int rank(Kata k) {
      final r = recalls[k.id];
      return r == null || r.seen == 0 ? -1 : r.box;
    }

    return (pool.toList()..sort((a, b) => rank(a).compareTo(rank(b))))
        .take(count)
        .toList();
  }

  int get points => days.fold(0, (s, d) => s + d.points);
  Rank get rank => rankFor(points);
  int get streak => currentStreak(days, now);

  PracticeDay get today =>
      days.where((d) => d.id == PracticeDay.idOf(now)).firstOrNull ??
      PracticeDay(id: PracticeDay.idOf(now));

  List<Award> get badges => badgesFor(
    challenges: challenges,
    attempts: attempts,
    katas: katas,
    recalls: recalls,
    days: days,
    sprints: sprints,
    now: now,
  );
}
