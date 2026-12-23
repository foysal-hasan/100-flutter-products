import 'package:hirely/core/core.dart';

import 'job.dart';
import 'profile.dart';

class MatchResult extends Equatable {
  const MatchResult({
    required this.score,
    required this.matched,
    required this.missing,
    required this.salaryFits,
    required this.placeFits,
    required this.levelFits,
  });

  /// 0 to 100.
  final int score;
  final List<String> matched;
  final List<String> missing;
  final bool salaryFits;
  final bool placeFits;
  final bool levelFits;

  String get label => switch (score) {
    >= 80 => 'Great match',
    >= 60 => 'Good match',
    >= 40 => 'Partial match',
    _ => 'Low match',
  };

  @override
  List<Object?> get props => [
    score,
    matched,
    missing,
    salaryFits,
    placeFits,
    levelFits,
  ];
}

/// Transparent fit score: skills 60, salary 15, place 15, level 10. Everything
/// the score uses is shown to the user.
MatchResult matchJob(Job job, Profile profile, {DateTime? now}) {
  final own = {for (final s in profile.skills) s.toLowerCase()};
  final matched = [
    for (final s in job.skills)
      if (own.contains(s.toLowerCase())) s,
  ];
  final missing = [
    for (final s in job.skills)
      if (!own.contains(s.toLowerCase())) s,
  ];
  final salaryFits =
      profile.desiredSalary == 0 || job.salaryMax >= profile.desiredSalary;
  final placeFits = job.remote
      ? profile.openToRemote
      : profile.location.isNotEmpty &&
            job.location.toLowerCase() == profile.location.toLowerCase();
  final years = profile.yearsOfExperience(now ?? DateTime.now());
  final levelFits = years >= job.level.years;
  final skillShare = job.skills.isEmpty
      ? 1.0
      : matched.length / job.skills.length;
  final score =
      skillShare * 60 +
      (salaryFits ? 15 : 0) +
      (placeFits ? 15 : 0) +
      (levelFits ? 10 : 0);
  return MatchResult(
    score: score.round(),
    matched: matched,
    missing: missing,
    salaryFits: salaryFits,
    placeFits: placeFits,
    levelFits: levelFits,
  );
}
