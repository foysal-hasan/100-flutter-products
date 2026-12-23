import 'package:habitloop/core/core.dart';

/// A break from all habits, such as a holiday. Both ends are included.
class Pause extends Entity {
  const Pause({
    required this.id,
    required this.start,
    required this.end,
    required this.reason,
  });

  @override
  final String id;
  final DateTime start;
  final DateTime end;
  final String reason;

  bool covers(DateTime day) =>
      !day.dateOnly.isBefore(start.dateOnly) &&
      !day.dateOnly.isAfter(end.dateOnly);

  @override
  List<Object?> get props => [id, start, end, reason];
}
