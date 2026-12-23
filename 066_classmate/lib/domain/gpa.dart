typedef Grade = ({String letter, double points});

/// Credits and current percentage of a course; score is null while ungraded.
typedef CourseResult = ({int credits, double? score});

const _scale = <(double, Grade)>[
  (93, (letter: 'A', points: 4.0)),
  (90, (letter: 'A-', points: 3.7)),
  (87, (letter: 'B+', points: 3.3)),
  (83, (letter: 'B', points: 3.0)),
  (80, (letter: 'B-', points: 2.7)),
  (77, (letter: 'C+', points: 2.3)),
  (73, (letter: 'C', points: 2.0)),
  (70, (letter: 'C-', points: 1.7)),
  (60, (letter: 'D', points: 1.0)),
];

Grade gradeFor(double score) {
  for (final (minimum, grade) in _scale) {
    if (score >= minimum) return grade;
  }
  return (letter: 'F', points: 0.0);
}

/// Credit-weighted GPA of graded courses; null when nothing is graded.
double? gpaOf(Iterable<CourseResult> results) {
  var points = 0.0;
  var credits = 0;
  for (final r in results) {
    if (r.score case final score?) {
      points += gradeFor(score).points * r.credits;
      credits += r.credits;
    }
  }
  return credits == 0 ? null : points / credits;
}

/// Average grade points the ungraded courses need to reach [target].
/// Null when every course already has a grade.
double? pointsNeeded(Iterable<CourseResult> results, double target) {
  var points = 0.0;
  var total = 0;
  var open = 0;
  for (final r in results) {
    total += r.credits;
    if (r.score case final score?) {
      points += gradeFor(score).points * r.credits;
    } else {
      open += r.credits;
    }
  }
  return open == 0 ? null : (target * total - points) / open;
}

/// Combines finished terms, given as GPA and credits, into one average.
double? cumulativeGpa(Iterable<({double gpa, int credits})> terms) {
  final credits = terms.fold(0, (s, t) => s + t.credits);
  if (credits == 0) return null;
  return terms.fold(0.0, (s, t) => s + t.gpa * t.credits) / credits;
}
