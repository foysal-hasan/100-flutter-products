import 'package:daybook/core/core.dart' show Entity;

import 'diary_entry.dart';

enum PromptTopic {
  today('Today'),
  gratitude('Gratitude'),
  memory('Memory'),
  self('Myself'),
  future('Future'),
  own('Your own');

  const PromptTopic(this.label);

  final String label;
}

/// A prompt written by the user.
class CustomPrompt extends Entity {
  const CustomPrompt({required this.id, required this.text});

  @override
  final String id;
  final String text;

  @override
  List<Object?> get props => [id, text];
}

const Map<PromptTopic, List<String>> promptLibrary = {
  PromptTopic.today: [
    'What made you smile today?',
    'Describe a sound you heard today.',
    'What did you notice for the first time?',
    'Which hour of today would you live again?',
    'What took more energy than it deserved?',
  ],
  PromptTopic.gratitude: [
    'Who are you grateful for?',
    'Which small comfort did you enjoy this week?',
    'What do you own that has served you well?',
  ],
  PromptTopic.memory: [
    'Describe a room you no longer live in.',
    'Which meal do you still think about?',
    'Who taught you something without knowing it?',
  ],
  PromptTopic.self: [
    'What are you putting off, and why?',
    'When did you last change your mind?',
    'What would you tell yourself a year ago?',
  ],
  PromptTopic.future: [
    'What would make tomorrow good?',
    'What do you want more of next season?',
    'Which skill would you start if nobody watched?',
  ],
};

/// Rotates daily through the library and the user's own prompts, so the same
/// date always shows the same prompt. [skip] moves on to the next ones.
String promptFor(
  DateTime day, {
  List<CustomPrompt> own = const [],
  int skip = 0,
}) {
  final all = [
    for (final list in promptLibrary.values) ...list,
    for (final p in own) p.text,
  ];
  final dayNumber =
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  return all[(dayNumber * 5 + skip) % all.length];
}

List<DiaryEntry> answersTo(String prompt, Iterable<DiaryEntry> entries) =>
    newestFirst(entries.where((e) => e.prompt == prompt));
