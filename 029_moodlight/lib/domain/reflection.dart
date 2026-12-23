import 'package:moodlight/core/core.dart';

/// Question to write about. One is suggested per day.
const prompts = [
  'What gave you energy today?',
  'Which small thing went better than expected?',
  'Who made your day easier, and how?',
  'What would you tell a friend who had your day?',
  'What can wait until tomorrow?',
  'When did you last laugh out loud?',
  'What are you looking forward to this week?',
  'What did you learn about yourself recently?',
  'Which place makes you feel calm?',
  'What are three things you are grateful for?',
  'What would make tomorrow a good day?',
  'What have you been putting off, and why?',
  'Describe a sound, smell or taste from today.',
  'What are you proud of this month?',
];

/// Same question all day, another one tomorrow.
String promptFor(DateTime day) =>
    prompts[DateTime.utc(
          day.year,
          day.month,
          day.day,
        ).difference(DateTime.utc(2024)).inDays %
        prompts.length];

/// A written answer to a prompt.
class Reflection extends Entity {
  const Reflection({
    required this.id,
    required this.prompt,
    required this.answer,
    required this.at,
  });

  @override
  final String id;
  final String prompt;
  final String answer;
  final DateTime at;

  @override
  List<Object?> get props => [id, prompt, answer, at];
}
