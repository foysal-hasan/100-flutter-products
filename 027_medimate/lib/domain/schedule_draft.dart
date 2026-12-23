import 'package:medimate/core/core.dart';

import 'medication.dart';

/// Schedule part of a medication while it is being edited.
class ScheduleDraft extends Equatable {
  const ScheduleDraft({
    required this.startDate,
    this.repeat = Repeat.daily,
    this.weekdays = const [1, 3, 5],
    this.intervalDays = 2,
    this.times = const [480],
    this.endDate,
    this.minHoursBetween,
    this.maxPerDay,
  });

  ScheduleDraft.of(Medication med)
    : this(
        startDate: med.startDate,
        repeat: med.repeat,
        weekdays: med.weekdays.isEmpty ? const [1, 3, 5] : med.weekdays,
        intervalDays: med.intervalDays,
        times: med.times.isEmpty ? const [480] : med.times,
        endDate: med.endDate,
        minHoursBetween: med.minHoursBetween,
        maxPerDay: med.maxPerDay,
      );

  final Repeat repeat;
  final List<int> weekdays;
  final int intervalDays;
  final List<int> times;
  final DateTime startDate;
  final DateTime? endDate;
  final int? minHoursBetween;
  final int? maxPerDay;

  /// Why this schedule cannot be saved, or null.
  String? get problem {
    if (repeat == Repeat.weekdays && weekdays.isEmpty) {
      return 'Choose at least one day';
    }
    if (endDate != null && endDate!.isBefore(startDate.dateOnly)) {
      return 'The last day is before the start';
    }
    return null;
  }

  ScheduleDraft copyWith({
    Repeat? repeat,
    List<int>? weekdays,
    int? intervalDays,
    List<int>? times,
    DateTime? startDate,
    DateTime? Function()? endDate,
    int? Function()? minHoursBetween,
    int? Function()? maxPerDay,
  }) => ScheduleDraft(
    repeat: repeat ?? this.repeat,
    weekdays: weekdays ?? this.weekdays,
    intervalDays: intervalDays ?? this.intervalDays,
    times: times ?? this.times,
    startDate: startDate ?? this.startDate,
    endDate: endDate == null ? this.endDate : endDate(),
    minHoursBetween: minHoursBetween == null
        ? this.minHoursBetween
        : minHoursBetween(),
    maxPerDay: maxPerDay == null ? this.maxPerDay : maxPerDay(),
  );

  @override
  List<Object?> get props => [
    repeat,
    weekdays,
    intervalDays,
    times,
    startDate,
    endDate,
    minHoursBetween,
    maxPerDay,
  ];
}
