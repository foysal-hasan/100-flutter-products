import 'package:calendo/core/core.dart' show Equatable;

/// The user's calendar habits. Drives grids, new events and availability.
class CalendarPrefs extends Equatable {
  const CalendarPrefs({
    this.weekStart = DateTime.monday,
    this.use24h = true,
    this.defaultMinutes = 60,
    this.defaultReminder = 10,
    this.workStart = 9,
    this.workEnd = 17,
    this.hideDeclined = false,
  });

  final int weekStart;
  final bool use24h;
  final int defaultMinutes;

  /// Minutes before the start; null adds no reminder.
  final int? defaultReminder;
  final int workStart;
  final int workEnd;
  final bool hideDeclined;

  bool isWorkday(DateTime day) => day.weekday <= DateTime.friday;

  @override
  List<Object?> get props => [
    weekStart,
    use24h,
    defaultMinutes,
    defaultReminder,
    workStart,
    workEnd,
    hideDeclined,
  ];
}
