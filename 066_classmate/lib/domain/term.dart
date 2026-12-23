import 'package:classmate/core/core.dart';

/// An academic term. Finished terms can carry a recorded GPA instead of
/// courses.
class Term extends Entity {
  const Term({
    required this.id,
    required this.name,
    required this.start,
    required this.end,
    this.recordedGpa,
    this.recordedCredits = 0,
  });

  @override
  final String id;
  final String name;

  /// First and last day, inclusive.
  final DateTime start;
  final DateTime end;
  final double? recordedGpa;
  final int recordedCredits;

  bool contains(DateTime day) =>
      !day.dateOnly.isBefore(start.dateOnly) &&
      !day.dateOnly.isAfter(end.dateOnly);

  /// 0 to 1 through the term.
  double progress(DateTime now) {
    final total = end.difference(start).inHours;
    return total <= 0
        ? 1
        : (now.difference(start).inHours / total).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [
    id,
    name,
    start,
    end,
    recordedGpa,
    recordedCredits,
  ];
}

/// Days without lessons.
class SchoolBreak extends Entity {
  const SchoolBreak({
    required this.id,
    required this.name,
    required this.start,
    required this.end,
  });

  @override
  final String id;
  final String name;
  final DateTime start;
  final DateTime end;

  bool contains(DateTime day) =>
      !day.dateOnly.isBefore(start.dateOnly) &&
      !day.dateOnly.isAfter(end.dateOnly);

  @override
  List<Object?> get props => [id, name, start, end];
}

/// The term covering [now], else the most recently started one, else the first
/// upcoming one.
Term? activeTerm(Iterable<Term> terms, DateTime now) {
  final sorted = terms.toList()..sort((a, b) => a.start.compareTo(b.start));
  if (sorted.isEmpty) return null;
  return sorted.where((t) => t.contains(now)).lastOrNull ??
      sorted.where((t) => t.start.isBefore(now)).lastOrNull ??
      sorted.first;
}

/// A term whose dates overlap [candidate].
Term? overlappingTerm(Iterable<Term> terms, Term candidate) => terms
    .where(
      (t) =>
          t.id != candidate.id &&
          !t.start.isAfter(candidate.end) &&
          !candidate.start.isAfter(t.end),
    )
    .firstOrNull;
