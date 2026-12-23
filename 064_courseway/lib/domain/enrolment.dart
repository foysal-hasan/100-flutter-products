import 'package:courseway/core/core.dart';

import 'course.dart';

const passMark = 0.7;
const attemptsPerDay = 3;
const minProjectWords = 30;

class QuizAttempt extends Equatable {
  const QuizAttempt({required this.at, required this.score});

  final DateTime at;
  final double score;

  bool get isPass => score >= passMark;

  @override
  List<Object?> get props => [at, score];
}

/// The learner's work on the course project.
class ProjectWork extends Equatable {
  const ProjectWork({
    this.text = '',
    this.checked = const {},
    this.submittedAt,
  });

  final String text;

  /// Indexes of rubric points the learner confirmed.
  final Set<int> checked;

  /// Null while it is a draft.
  final DateTime? submittedAt;

  int get words => wordCount(text);
  bool get isSubmitted => submittedAt != null;

  /// What is missing before it can be handed in, or null.
  String? problem(ProjectBrief brief) {
    final missing = minProjectWords - words;
    if (missing > 0) return 'Write $missing more words';
    if (checked.length < brief.rubric.length) return 'Check every point';
    return null;
  }

  @override
  List<Object?> get props => [text, checked, submittedAt];
}

int wordCount(String text) =>
    text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;

enum CourseStage { learning, project, quiz, certified }

/// Everything the learner has done in one course. The id is the course id.
class Enrolment extends Entity {
  const Enrolment({
    required this.id,
    required this.enrolledAt,
    this.completed = const {},
    this.attempts = const [],
    this.project = const ProjectWork(),
    this.certifiedAt,
    this.isFocus = false,
  });

  @override
  final String id;
  final DateTime enrolledAt;

  /// Finished lessons with their completion time.
  final Map<String, DateTime> completed;
  final List<QuizAttempt> attempts;
  final ProjectWork project;
  final DateTime? certifiedAt;

  /// The focus course comes first in the study plan.
  final bool isFocus;

  bool get isCertified => certifiedAt != null;
  double? get bestScore => attempts.isEmpty
      ? null
      : attempts.map((a) => a.score).reduce((a, b) => a > b ? a : b);

  int doneIn(Course course) =>
      course.lessons.where((l) => completed.containsKey(l.id)).length;

  double progress(Course course) =>
      course.lessons.isEmpty ? 0 : doneIn(course) / course.lessons.length;

  bool isLessonOpen(Course course, int index) =>
      index == 0 || completed.containsKey(course.lessons[index - 1].id);

  /// First unfinished lesson, or null.
  Lesson? nextLesson(Course course) =>
      course.lessons.where((l) => !completed.containsKey(l.id)).firstOrNull;

  CourseStage stage(Course course) => isCertified
      ? CourseStage.certified
      : nextLesson(course) != null
      ? CourseStage.learning
      : !project.isSubmitted
      ? CourseStage.project
      : CourseStage.quiz;

  int attemptsLeft(DateTime now) =>
      attemptsPerDay - attempts.where((a) => a.at.isSameDay(now)).length;

  /// Certificate number, stable for this course and date.
  String? get certificateCode {
    final at = certifiedAt;
    if (at == null) return null;
    final seed = '$id${Fmt.pattern('yMMdd', at)}'.codeUnits.fold(
      7,
      (hash, unit) => (hash * 31 + unit) % 0xFFFFFF,
    );
    return 'CW-${Fmt.pattern('yMM', at)}-'
        '${seed.toRadixString(16).toUpperCase().padLeft(6, '0')}';
  }

  Enrolment completeLesson(String lessonId, DateTime now) =>
      completed.containsKey(lessonId)
      ? this
      : _with(completed: {...completed, lessonId: now});

  Enrolment saveDraft(String text, Set<int> checked) => project.isSubmitted
      ? this
      : _with(
          project: ProjectWork(text: text, checked: checked),
        );

  Enrolment submitProject(ProjectBrief brief, DateTime now) =>
      project.problem(brief) != null
      ? this
      : _with(
          project: ProjectWork(
            text: project.text,
            checked: project.checked,
            submittedAt: now,
          ),
        );

  /// Reopens a handed-in project for changes. Certified work is final.
  Enrolment reopenProject() => isCertified
      ? this
      : _with(
          project: ProjectWork(text: project.text, checked: project.checked),
        );

  /// Records an attempt and certifies on the first pass.
  Enrolment submitQuiz(double score, DateTime now) => attemptsLeft(now) <= 0
      ? this
      : _with(
          attempts: [
            ...attempts,
            QuizAttempt(at: now, score: score),
          ],
          certifiedAt: certifiedAt ?? (score >= passMark ? now : null),
        );

  Enrolment focus({required bool isFocus}) => _with(isFocus: isFocus);

  Enrolment _with({
    Map<String, DateTime>? completed,
    List<QuizAttempt>? attempts,
    ProjectWork? project,
    DateTime? certifiedAt,
    bool? isFocus,
  }) => Enrolment(
    id: id,
    enrolledAt: enrolledAt,
    completed: completed ?? this.completed,
    attempts: attempts ?? this.attempts,
    project: project ?? this.project,
    certifiedAt: certifiedAt ?? this.certifiedAt,
    isFocus: isFocus ?? this.isFocus,
  );

  @override
  List<Object?> get props => [
    id,
    enrolledAt,
    completed,
    attempts,
    project,
    certifiedAt,
    isFocus,
  ];
}

/// Fraction of [answers] matching the quiz, 0 for an empty quiz.
double gradeQuiz(List<QuizItem> quiz, Map<int, int> answers) {
  if (quiz.isEmpty) return 0;
  final hits = quiz.indexed.where((q) => answers[q.$1] == q.$2.answer).length;
  return hits / quiz.length;
}
