import 'package:classmate/core/core.dart';

enum Presence {
  present('Present'),
  late('Late'),
  absent('Absent'),
  excused('Excused');

  const Presence(this.label);
  final String label;
}

/// Presence in one lesson; [id] is the lesson key.
class AttendanceMark extends Entity {
  const AttendanceMark({
    required this.id,
    required this.courseId,
    required this.start,
    required this.presence,
  });

  @override
  final String id;
  final String courseId;
  final DateTime start;
  final Presence presence;

  @override
  List<Object?> get props => [id, courseId, start, presence];
}

/// Totals over a set of marks. Excused lessons do not count either way.
class AttendanceSummary extends Equatable {
  const AttendanceSummary({required this.attended, required this.counted});

  factory AttendanceSummary.of(Iterable<AttendanceMark> marks) {
    final counted = marks.where((m) => m.presence != Presence.excused);
    return AttendanceSummary(
      attended: counted.where((m) => m.presence != Presence.absent).length,
      counted: counted.length,
    );
  }

  final int attended;
  final int counted;

  /// 0 to 1; null before the first mark.
  double? get rate => counted == 0 ? null : attended / counted;

  bool isBelow(int minimumPercent) => attended * 100 < minimumPercent * counted;

  /// Lessons that can still be missed in a row without dropping below
  /// [minimumPercent].
  int skippable(int minimumPercent) {
    if (minimumPercent <= 0 || isBelow(minimumPercent)) return 0;
    return attended * 100 ~/ minimumPercent - counted;
  }

  /// Lessons to attend in a row to climb back to [minimumPercent]. Null when
  /// the minimum is 100 and a lesson was missed.
  int? recovery(int minimumPercent) {
    if (!isBelow(minimumPercent)) return 0;
    if (minimumPercent >= 100) return null;
    final gap = minimumPercent * counted - attended * 100;
    return (gap / (100 - minimumPercent)).ceil();
  }

  @override
  List<Object?> get props => [attended, counted];
}
