import 'package:inkpad/core/core.dart';

import 'note.dart';

const journalPrompts = [
  'What made today different from yesterday?',
  'Which small thing went well?',
  'What are you looking forward to?',
  'Who helped you recently, and how?',
  'What would you like to remember about this week?',
  'Which decision are you putting off?',
  'Describe the room you are in.',
  'What did you learn that surprised you?',
  'What can wait until tomorrow?',
  'When did you last lose track of time?',
];

/// The same prompt all day, a different one tomorrow.
String promptFor(DateTime day) {
  final days = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2020)).inDays;
  return journalPrompts[days % journalPrompts.length];
}

/// Journal entries by day, without archived or trashed notes.
Map<DateTime, Note> journalEntries(List<Note> notes) => {
  for (final n in notes)
    if (n.isJournal && n.status == NoteStatus.active) n.journalDay!.dateOnly: n,
};

/// Days in a row with an entry. An empty today does not break the streak yet.
int journalStreak(Map<DateTime, Note> entries, DateTime now) {
  var streak = 0;
  var day = now.dateOnly;
  if (!entries.containsKey(day)) {
    day = DateTime(day.year, day.month, day.day - 1);
  }
  while (entries.containsKey(day)) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}

int longestStreak(Map<DateTime, Note> entries) {
  final days = entries.keys.toList()..sort();
  var best = 0;
  var run = 0;
  DateTime? previous;
  for (final day in days) {
    final follows =
        previous != null &&
        day == DateTime(previous.year, previous.month, previous.day + 1);
    run = follows ? run + 1 : 1;
    if (run > best) best = run;
    previous = day;
  }
  return best;
}
