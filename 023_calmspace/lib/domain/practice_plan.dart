import 'package:calmspace/core/core.dart';

import 'breathing.dart';
import 'course.dart';
import 'meditation.dart';
import 'practice.dart';

/// What the player runs: a session, a lesson or a silent timer.
class PracticePlan extends Equatable {
  const PracticePlan({
    required this.title,
    required this.minutes,
    required this.color,
    this.steps = const [],
    this.meditationId,
    this.courseId,
    this.lesson,
    this.timer,
  });

  PracticePlan.session(Meditation m)
    : this(
        title: m.title,
        minutes: m.minutes,
        color: m.color,
        steps: m.steps,
        meditationId: m.id,
      );

  PracticePlan.lesson(Course course, int index)
    : this(
        title: course.lessons[index].title,
        minutes: course.lessons[index].minutes,
        color: course.color,
        steps: course.lessons[index].steps,
        courseId: course.id,
        lesson: index,
      );

  PracticePlan.timer(TimerPreset preset)
    : this(
        title: preset.name,
        minutes: preset.minutes,
        color: 0xFF4C5F7A,
        timer: preset,
      );

  final String title;
  final int minutes;
  final int color;
  final List<String> steps;
  final String? meditationId;
  final String? courseId;
  final int? lesson;
  final TimerPreset? timer;

  Sitting complete({
    required String id,
    required DateTime date,
    required int minutes,
    int? before,
  }) => Sitting(
    id: id,
    title: title,
    date: date,
    minutes: minutes,
    meditationId: meditationId,
    courseId: courseId,
    lesson: lesson,
    before: before,
  );

  @override
  List<Object?> get props => [
    title,
    minutes,
    color,
    steps,
    meditationId,
    courseId,
    lesson,
    timer,
  ];
}
