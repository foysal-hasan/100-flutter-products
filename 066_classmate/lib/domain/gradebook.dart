import 'package:classmate/core/core.dart';

import 'course.dart';

/// One mark, for example 42 of 50 in the midterm.
class GradeItem extends Entity {
  const GradeItem({
    required this.id,
    required this.courseId,
    required this.category,
    required this.title,
    required this.score,
    required this.outOf,
    required this.date,
  });

  @override
  final String id;
  final String courseId;

  /// Name of a [GradeWeight] of the course.
  final String category;
  final String title;
  final double score;
  final double outOf;
  final DateTime date;

  double get percent => outOf <= 0 ? 0 : score / outOf * 100;

  @override
  List<Object?> get props => [
    id,
    courseId,
    category,
    title,
    score,
    outOf,
    date,
  ];
}

/// Marks of one course with weighted totals.
class Gradebook {
  Gradebook(this.course, Iterable<GradeItem> all)
    : items = all.where((i) => i.courseId == course.id).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  final Course course;
  final List<GradeItem> items;

  /// Points-weighted average of a category in percent; null without marks.
  double? averageOf(String category) {
    var score = 0.0;
    var outOf = 0.0;
    for (final i in items.where((i) => i.category == category)) {
      score += i.score;
      outOf += i.outOf;
    }
    return outOf <= 0 ? null : score / outOf * 100;
  }

  /// Share of the final mark that has at least one result.
  int get gradedWeight => course.weights
      .where((w) => averageOf(w.name) != null)
      .fold(0, (s, w) => s + w.percent);

  int get openWeight =>
      course.weights.fold(0, (s, w) => s + w.percent) - gradedWeight;

  double get _earned => course.weights.fold(
    0,
    (s, w) => s + (averageOf(w.name) ?? 0) * w.percent / 100,
  );

  /// Current percentage over graded components only; null without marks.
  double? get score => gradedWeight == 0 ? null : _earned * 100 / gradedWeight;

  /// Average percentage needed in the open components to finish at [target].
  /// Null when nothing is open.
  double? neededFor(num target) =>
      openWeight <= 0 ? null : (target - _earned) * 100 / openWeight;

  /// Final percentage if the open components average [assumed].
  double projected(double assumed) => _earned + assumed * openWeight / 100;

  /// Running course percentage after each mark, oldest first.
  List<double> get trend {
    final ordered = items.reversed.toList();
    return [
      for (var i = 1; i <= ordered.length; i++)
        Gradebook(course, ordered.take(i)).score!,
    ];
  }
}
