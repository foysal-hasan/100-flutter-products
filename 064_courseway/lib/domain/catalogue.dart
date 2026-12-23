import 'package:courseway/core/core.dart';

import 'course.dart';

enum CourseSort {
  popular('Most learners'),
  rating('Best rated'),
  shortest('Shortest first'),
  newest('Recently updated');

  const CourseSort(this.label);

  final String label;
}

/// Search, filter and order of the catalogue.
class CourseQuery extends Equatable {
  const CourseQuery({
    this.text = '',
    this.category,
    this.level,
    this.maxMinutes,
    this.savedOnly = false,
    this.sort = CourseSort.popular,
  });

  final String text;
  final String? category;
  final Level? level;
  final int? maxMinutes;
  final bool savedOnly;
  final CourseSort sort;

  /// Filters set in the filter sheet, for the badge.
  int get filterCount =>
      [level != null, maxMinutes != null, savedOnly].where((set) => set).length;

  bool get isActive =>
      text.trim().isNotEmpty || category != null || filterCount > 0;

  CourseQuery copyWith({
    String? text,
    String? Function()? category,
    Level? Function()? level,
    int? Function()? maxMinutes,
    bool? savedOnly,
    CourseSort? sort,
  }) => CourseQuery(
    text: text ?? this.text,
    category: category == null ? this.category : category(),
    level: level == null ? this.level : level(),
    maxMinutes: maxMinutes == null ? this.maxMinutes : maxMinutes(),
    savedOnly: savedOnly ?? this.savedOnly,
    sort: sort ?? this.sort,
  );

  List<Course> apply(
    List<Course> courses, {
    required Map<String, String> teacherNames,
    required Map<String, double> ratings,
    required Set<String> saved,
  }) {
    final needle = text.trim().toLowerCase();
    bool matches(Course c) => [
      c.title,
      c.category,
      teacherNames[c.teacherId] ?? '',
      for (final l in c.lessons) l.title,
    ].join(' ').toLowerCase().contains(needle);
    return courses
        .where(
          (c) =>
              matches(c) &&
              (category == null || c.category == category) &&
              (level == null || c.level == level) &&
              (maxMinutes == null || c.minutes <= maxMinutes!) &&
              (!savedOnly || saved.contains(c.id)),
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          CourseSort.popular => b.learners.compareTo(a.learners),
          CourseSort.rating => (ratings[b.id] ?? 0).compareTo(
            ratings[a.id] ?? 0,
          ),
          CourseSort.shortest => a.minutes.compareTo(b.minutes),
          CourseSort.newest => b.updatedAt.compareTo(a.updatedAt),
        },
      );
  }

  @override
  List<Object?> get props => [
    text,
    category,
    level,
    maxMinutes,
    savedOnly,
    sort,
  ];
}
