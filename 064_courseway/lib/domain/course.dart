import 'package:courseway/core/core.dart';

enum Level {
  beginner('Beginner'),
  intermediate('Intermediate');

  const Level(this.label);

  final String label;
}

enum BlockKind { p, key, ex, tip, code }

class LessonBlock extends Equatable {
  const LessonBlock(this.kind, this.text);

  final BlockKind kind;
  final String text;

  @override
  List<Object?> get props => [kind, text];
}

class QuizItem extends Equatable {
  const QuizItem({
    required this.question,
    required this.options,
    required this.answer,
    required this.why,
  });

  final String question;
  final List<String> options;
  final int answer;
  final String why;

  @override
  List<Object?> get props => [question, options, answer, why];
}

class Lesson extends Equatable {
  const Lesson({
    required this.id,
    required this.title,
    required this.minutes,
    required this.blocks,
    required this.check,
  });

  final String id;
  final String title;
  final int minutes;
  final List<LessonBlock> blocks;

  /// Question that has to be answered right to finish the lesson.
  final QuizItem check;

  @override
  List<Object?> get props => [id, title, minutes, blocks, check];
}

/// Practical task at the end of a course.
class ProjectBrief extends Equatable {
  const ProjectBrief({
    required this.title,
    required this.brief,
    required this.rubric,
  });

  final String title;
  final String brief;
  final List<String> rubric;

  @override
  List<Object?> get props => [title, brief, rubric];
}

class Course extends Entity {
  const Course({
    required this.id,
    required this.title,
    required this.teacherId,
    required this.category,
    required this.level,
    required this.color,
    required this.about,
    required this.outcomes,
    required this.lessons,
    required this.quiz,
    required this.project,
    required this.learners,
    required this.updatedAt,
  });

  @override
  final String id;
  final String title;
  final String teacherId;
  final String category;
  final Level level;
  final int color;
  final String about;
  final List<String> outcomes;
  final List<Lesson> lessons;
  final List<QuizItem> quiz;
  final ProjectBrief project;
  final int learners;
  final DateTime updatedAt;

  int get minutes => lessons.fold(0, (sum, l) => sum + l.minutes);

  Lesson? lesson(String lessonId) =>
      lessons.where((l) => l.id == lessonId).firstOrNull;

  @override
  List<Object?> get props => [
    id,
    title,
    teacherId,
    category,
    level,
    color,
    about,
    outcomes,
    lessons,
    quiz,
    project,
    learners,
    updatedAt,
  ];
}

class Teacher extends Entity {
  const Teacher({
    required this.id,
    required this.name,
    required this.role,
    required this.bio,
  });

  @override
  final String id;
  final String name;
  final String role;
  final String bio;

  @override
  List<Object?> get props => [id, name, role, bio];
}

/// Courses that build on each other.
class LearningPath extends Entity {
  const LearningPath({
    required this.id,
    required this.title,
    required this.description,
    required this.color,
    required this.courseIds,
  });

  @override
  final String id;
  final String title;
  final String description;
  final int color;
  final List<String> courseIds;

  @override
  List<Object?> get props => [id, title, description, color, courseIds];
}
