import 'package:lingoleap/core/core.dart';

class StoryLine extends Equatable {
  const StoryLine({
    required this.speaker,
    required this.spanish,
    required this.english,
  });

  /// Empty for narration.
  final String speaker;
  final String spanish;
  final String english;

  @override
  List<Object?> get props => [speaker, spanish, english];
}

class StoryQuestion extends Equatable {
  const StoryQuestion({
    required this.prompt,
    required this.options,
    required this.answer,
  });

  final String prompt;
  final List<String> options;
  final int answer;

  @override
  List<Object?> get props => [prompt, options, answer];
}

/// A short dialogue, unlocked with its unit.
class Story extends Entity {
  const Story({
    required this.id,
    required this.unitId,
    required this.title,
    required this.summary,
    required this.icon,
    required this.lines,
    required this.questions,
  });

  @override
  final String id;
  final String unitId;
  final String title;
  final String summary;
  final String icon;
  final List<StoryLine> lines;
  final List<StoryQuestion> questions;

  @override
  List<Object?> get props => [
    id,
    unitId,
    title,
    summary,
    icon,
    lines,
    questions,
  ];
}
