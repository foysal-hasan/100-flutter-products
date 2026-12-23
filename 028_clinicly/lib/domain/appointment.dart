import 'package:clinicly/core/core.dart';

enum VisitType {
  consultation('Consultation', 30, 1),
  followUp('Follow-up', 15, 0.6),
  extended('Extended visit', 60, 1.7);

  const VisitType(this.label, this.minutes, this.feeFactor);

  final String label;
  final int minutes;

  /// Price relative to the doctor's consultation fee.
  final double feeFactor;
}

enum VisitMode {
  clinic('At the clinic'),
  video('Video');

  const VisitMode(this.label);

  final String label;
}

enum VisitStatus {
  upcoming('Upcoming'),
  completed('Completed'),
  cancelled('Cancelled');

  const VisitStatus(this.label);

  final String label;
}

class Appointment extends Entity {
  const Appointment({
    required this.id,
    required this.doctorId,
    required this.patientId,
    required this.start,
    required this.reason,
    this.type = VisitType.consultation,
    this.mode = VisitMode.clinic,
    this.isCancelled = false,
    this.intake,
    this.wantsEarlier = false,
  });

  @override
  final String id;
  final String doctorId;
  final String patientId;
  final DateTime start;
  final VisitType type;
  final VisitMode mode;
  final String reason;
  final bool isCancelled;

  /// Answers given at check-in; null until then.
  final String? intake;

  /// Tell the patient when an earlier time opens up.
  final bool wantsEarlier;

  DateTime get end => start.add(Duration(minutes: type.minutes));

  bool get isCheckedIn => intake != null;

  VisitStatus statusAt(DateTime now) => isCancelled
      ? VisitStatus.cancelled
      : end.isAfter(now)
      ? VisitStatus.upcoming
      : VisitStatus.completed;

  bool isUpcoming(DateTime now) => statusAt(now) == VisitStatus.upcoming;

  /// Check-in opens three days ahead and closes at the start.
  bool canCheckIn(DateTime now) =>
      !isCancelled &&
      !isCheckedIn &&
      now.isBefore(start) &&
      start.difference(now) <= const Duration(days: 3);

  /// Moving a visit is possible until four hours before it.
  bool canReschedule(DateTime now) =>
      !isCancelled && start.difference(now) >= const Duration(hours: 4);

  bool canCancel(DateTime now) => !isCancelled && now.isBefore(start);

  Appointment copyWith({
    DateTime? start,
    VisitType? type,
    VisitMode? mode,
    String? reason,
    bool? isCancelled,
    String? intake,
    bool? wantsEarlier,
  }) => Appointment(
    id: id,
    doctorId: doctorId,
    patientId: patientId,
    start: start ?? this.start,
    type: type ?? this.type,
    mode: mode ?? this.mode,
    reason: reason ?? this.reason,
    isCancelled: isCancelled ?? this.isCancelled,
    intake: intake ?? this.intake,
    wantsEarlier: wantsEarlier ?? this.wantsEarlier,
  );

  @override
  List<Object?> get props => [
    id,
    doctorId,
    patientId,
    start,
    type,
    mode,
    reason,
    isCancelled,
    intake,
    wantsEarlier,
  ];
}
