import 'package:fastwindow/core/core.dart';

/// How a fast felt, from hardest to easiest.
enum Feeling {
  rough('Rough'),
  hard('Hard'),
  fine('Fine'),
  easy('Easy'),
  great('Great');

  const Feeling(this.label);

  final String label;

  int get score => index + 1;
}

class Fast extends Entity {
  const Fast({
    required this.id,
    required this.goalHours,
    required this.start,
    this.end,
    this.feeling,
    this.note = '',
  });

  @override
  final String id;
  final int goalHours;
  final DateTime start;

  /// Null while the fast is running.
  final DateTime? end;
  final Feeling? feeling;
  final String note;

  bool get isActive => end == null;

  DateTime get goalTime => start.add(Duration(hours: goalHours));

  Duration elapsed(DateTime now) {
    final value = (end ?? now).difference(start);
    return value.isNegative ? Duration.zero : value;
  }

  double progress(DateTime now) =>
      goalHours <= 0 ? 0 : elapsed(now).inSeconds / (goalHours * 3600);

  bool reachedGoal(DateTime now) => progress(now) >= 1;

  Fast copyWith({DateTime? start, int? goalHours}) => Fast(
    id: id,
    goalHours: goalHours ?? this.goalHours,
    start: start ?? this.start,
    end: end,
    feeling: feeling,
    note: note,
  );

  @override
  List<Object?> get props => [id, goalHours, start, end, feeling, note];
}

/// A remark made while a fast was running.
class FastNote extends Entity {
  const FastNote({
    required this.id,
    required this.fastId,
    required this.at,
    required this.feeling,
    this.text = '',
  });

  @override
  final String id;
  final String fastId;
  final DateTime at;
  final Feeling feeling;
  final String text;

  @override
  List<Object?> get props => [id, fastId, at, feeling, text];
}

/// Longest fast the app accepts, to catch a forgotten timer.
const maxFastHours = 48;

/// Beyond every plan in the app; the timer then suggests stopping.
const longFastHours = 24;

/// Why [start] to [end] cannot be saved, or null. A null [end] is a running
/// fast. [exceptId] is the fast being edited.
String? fastProblem({
  required DateTime start,
  required DateTime? end,
  required Iterable<Fast> fasts,
  required DateTime now,
  String? exceptId,
}) {
  final until = end ?? now;
  if (start.isAfter(now)) return 'The start is in the future';
  if (until.isAfter(now)) return 'The end is in the future';
  if (!until.isAfter(start)) return 'The end must be after the start';
  if (until.difference(start).inMinutes > maxFastHours * 60) {
    return 'That is longer than $maxFastHours hours. Check the dates';
  }
  for (final other in fasts) {
    if (other.id == exceptId) continue;
    if (start.isBefore(other.end ?? now) && until.isAfter(other.start)) {
      return other.isActive
          ? 'This overlaps the running fast'
          : 'This overlaps the fast that ended ${Fmt.weekday(other.end!)}';
    }
  }
  return null;
}

/// Plain description of how long ago the last meal was.
String stageFor(Duration elapsed) => switch (elapsed.inHours) {
  < 4 => 'Just getting started',
  < 8 => 'Settling in',
  < 12 => 'Through the first half',
  < 16 => 'Well on the way',
  < longFastHours => 'A long stretch',
  _ => 'Longer than any plan',
};

/// `16h 05m`
String formatHours(Duration value) =>
    '${value.inHours}h ${(value.inMinutes % 60).toString().padLeft(2, '0')}m';
