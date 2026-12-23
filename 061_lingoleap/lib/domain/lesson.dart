import 'package:lingoleap/core/core.dart';

class Lesson extends Entity {
  const Lesson({
    required this.id,
    required this.unitId,
    required this.title,
    required this.icon,
  });

  @override
  final String id;
  final String unitId;
  final String title;
  final String icon;

  @override
  List<Object?> get props => [id, unitId, title, icon];
}

/// A grammar explanation with example pairs.
class GrammarTip extends Equatable {
  const GrammarTip({
    required this.title,
    required this.body,
    required this.examples,
  });

  final String title;
  final String body;

  /// Spanish on the left, English on the right.
  final List<(String, String)> examples;

  @override
  List<Object?> get props => [title, body, examples];
}

class CourseUnit extends Entity {
  const CourseUnit({
    required this.id,
    required this.number,
    required this.title,
    required this.goal,
    required this.tips,
  });

  @override
  final String id;
  final int number;
  final String title;
  final String goal;
  final List<GrammarTip> tips;

  @override
  List<Object?> get props => [id, number, title, goal, tips];
}

enum LessonStatus { done, current, locked }

/// Order and unlock rules of the course.
class CoursePath {
  const CoursePath({required this.lessons, required this.completed});

  final List<Lesson> lessons;
  final Set<String> completed;

  /// First unfinished lesson, or null when the course is complete.
  Lesson? get current =>
      lessons.where((l) => !completed.contains(l.id)).firstOrNull;

  LessonStatus statusOf(Lesson lesson) => completed.contains(lesson.id)
      ? LessonStatus.done
      : lesson.id == current?.id
      ? LessonStatus.current
      : LessonStatus.locked;

  List<Lesson> inUnit(String unitId) =>
      lessons.where((l) => l.unitId == unitId).toList();

  int doneIn(String unitId) =>
      inUnit(unitId).where((l) => completed.contains(l.id)).length;

  bool isUnitDone(String unitId) => doneIn(unitId) == inUnit(unitId).length;

  /// A unit opens once every lesson before it is finished.
  bool isUnitOpen(String unitId) =>
      isUnitDone(unitId) || current?.unitId == unitId;
}
