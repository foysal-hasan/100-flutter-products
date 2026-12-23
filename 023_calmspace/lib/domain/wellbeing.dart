import 'package:calmspace/core/core.dart';

import 'meditation.dart';
import 'practice.dart';

const moodLevels = ['Heavy', 'Low', 'Okay', 'Good', 'Light'];

/// A moment of noticing how things are.
class CheckIn extends Entity {
  const CheckIn({
    required this.id,
    required this.date,
    required this.level,
    this.feelings = const [],
    this.note = '',
  });

  @override
  final String id;
  final DateTime date;

  /// From 1, heavy, to 5, light.
  final int level;
  final List<Mood> feelings;
  final String note;

  String get label => moodLevels[level - 1];

  @override
  List<Object?> get props => [id, date, level, feelings, note];
}

class JournalEntry extends Entity {
  const JournalEntry({
    required this.id,
    required this.date,
    required this.prompt,
    required this.text,
    this.sittingId,
  });

  static const prompts = [
    'What are you grateful for today?',
    'What can wait until tomorrow?',
    'What did you notice?',
    'Who made your day lighter?',
    'What would you tell a friend who felt like this?',
    'Where in your body do you feel today?',
  ];

  static String promptFor(DateTime day) =>
      prompts[(day.month * 31 + day.day) % prompts.length];

  @override
  final String id;
  final DateTime date;
  final String prompt;
  final String text;

  /// Practice this was written after, if any.
  final String? sittingId;

  @override
  List<Object?> get props => [id, date, prompt, text, sittingId];
}

/// Average mood per day for the [count] days ending on [today]. Days without a
/// check-in are null.
List<(DateTime, double?)> moodByDay(
  List<CheckIn> checkIns,
  DateTime today, {
  int count = 14,
}) => [
  for (var i = count - 1; i >= 0; i--)
    () {
      final day = daysBefore(today, i);
      final levels = [
        for (final c in checkIns)
          if (c.date.isSameDay(day)) c.level,
      ];
      return (
        day,
        levels.isEmpty ? null : levels.reduce((a, b) => a + b) / levels.length,
      );
    }(),
];

/// What a practice tends to do to the mood.
class MoodLift extends Equatable {
  const MoodLift(this.title, this.average, this.count);

  final String title;
  final double average;
  final int count;

  @override
  List<Object?> get props => [title, average, count];
}

/// Practices ranked by average lift. One result is an anecdote, so at least
/// [minimum] rated practices are needed.
List<MoodLift> whatHelps(List<Sitting> sittings, {int minimum = 2}) {
  final lifts = <String, List<int>>{};
  for (final s in sittings) {
    if (s.lift != null) (lifts[s.title] ??= []).add(s.lift!);
  }
  return [
    for (final MapEntry(:key, :value) in lifts.entries)
      if (value.length >= minimum)
        MoodLift(
          key,
          value.reduce((a, b) => a + b) / value.length,
          value.length,
        ),
  ]..sort((a, b) => b.average.compareTo(a.average));
}

class Suggestion extends Equatable {
  const Suggestion(this.session, this.reason);

  final Meditation session;
  final String reason;

  @override
  List<Object?> get props => [session, reason];
}

/// Sessions for [mood] at this hour, best first. Prefers what has helped
/// before and the usual length, and avoids repeating yesterday.
List<Suggestion> suggest({
  required List<Meditation> sessions,
  required List<Sitting> sittings,
  required Mood mood,
  required DateTime now,
  required int preferredMinutes,
}) {
  final helped = {
    for (final lift in whatHelps(sittings, minimum: 1)) lift.title: lift,
  };
  final recent = {
    for (final s in sittings)
      if (!s.date.isBefore(daysBefore(now, 1))) s.title,
  };
  final late = now.hour >= 20 || now.hour < 4;
  final scored = <(double, Suggestion)>[];
  for (final m in sessions) {
    if (!m.moods.contains(mood)) continue;
    final lift = helped[m.title]?.average ?? 0;
    final fits = (m.minutes - preferredMinutes).abs() <= 3;
    final sleepy = late && m.topic == Topic.sleep;
    final score =
        lift +
        (fits ? 1.5 : 0) +
        (sleepy ? 2 : 0) +
        (m.isFavorite ? 0.5 : 0) -
        (recent.contains(m.title) ? 3 : 0);
    final reason = sleepy
        ? 'For winding down tonight'
        : lift >= 1
        ? 'Lifted your mood before'
        : fits
        ? 'Fits your usual $preferredMinutes minutes'
        : 'For when you feel ${mood.label.toLowerCase()}';
    scored.add((score, Suggestion(m, reason)));
  }
  scored.sort((a, b) {
    final order = b.$1.compareTo(a.$1);
    return order != 0 ? order : a.$2.session.id.compareTo(b.$2.session.id);
  });
  return [for (final (_, s) in scored) s];
}
