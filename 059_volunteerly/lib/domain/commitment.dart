import 'package:volunteerly/core/core.dart';

import 'opportunity.dart';

enum CommitmentStatus { waiting, booked, checkedIn, submitted, cancelled }

/// Groups can object to submitted hours for this long; then they count.
const reviewPeriod = Duration(hours: 48);

/// Cancelling later than this before the start hurts reliability.
const freeCancellation = Duration(hours: 24);

/// Check-in opens this long before the start.
const checkInLead = Duration(minutes: 30);

const maxHoursPerDay = 10.0;

/// The signed-in user's part in a shift, or hours logged by hand.
class Commitment extends Entity {
  const Commitment({
    required this.id,
    required this.title,
    required this.cause,
    required this.start,
    required this.hours,
    required this.group,
    this.opportunityId,
    this.shiftId,
    this.status = CommitmentStatus.booked,
    this.waitPosition = 0,
    this.checkedInAt,
    this.submittedAt,
    this.isLateCancel = false,
    this.impact = 0,
    this.impactUnit = '',
    this.note = '',
  });

  @override
  final String id;
  final String? opportunityId;

  /// Null for hours logged by hand.
  final String? shiftId;
  final String title;

  /// Name of the organisation or person in charge.
  final String group;
  final Cause cause;
  final DateTime start;
  final double hours;
  final CommitmentStatus status;

  /// People ahead of the user plus one, while waiting.
  final int waitPosition;
  final DateTime? checkedInAt;
  final DateTime? submittedAt;
  final bool isLateCancel;

  /// Amount of [impactUnit] achieved with these hours.
  final double impact;
  final String impactUnit;
  final String note;

  DateTime get end => start.add(Duration(minutes: (hours * 60).round()));

  bool get isManual => shiftId == null;

  bool get isDone => status == CommitmentStatus.submitted;

  /// Holds a place in the calendar.
  bool get isActive =>
      status == CommitmentStatus.booked || status == CommitmentStatus.checkedIn;

  bool isApproved(DateTime now) =>
      isDone && now.difference(submittedAt ?? start) >= reviewPeriod;

  Commitment copyWith({
    String? title,
    String? group,
    Cause? cause,
    DateTime? start,
    double? hours,
    CommitmentStatus? status,
    DateTime? checkedInAt,
    DateTime? submittedAt,
    bool? isLateCancel,
    double? impact,
    String? note,
  }) => Commitment(
    id: id,
    opportunityId: opportunityId,
    shiftId: shiftId,
    title: title ?? this.title,
    group: group ?? this.group,
    cause: cause ?? this.cause,
    start: start ?? this.start,
    hours: hours ?? this.hours,
    status: status ?? this.status,
    waitPosition: waitPosition,
    checkedInAt: checkedInAt ?? this.checkedInAt,
    submittedAt: submittedAt ?? this.submittedAt,
    isLateCancel: isLateCancel ?? this.isLateCancel,
    impact: impact ?? this.impact,
    impactUnit: impactUnit,
    note: note ?? this.note,
  );

  @override
  List<Object?> get props => [
    id,
    opportunityId,
    shiftId,
    title,
    group,
    cause,
    start,
    hours,
    status,
    waitPosition,
    checkedInAt,
    submittedAt,
    isLateCancel,
    impact,
    impactUnit,
    note,
  ];
}

/// A booked shift that overlaps [shift]. Back-to-back shifts are fine.
Commitment? clashWith(Shift shift, Iterable<Commitment> items) => items
    .where(
      (c) =>
          c.isActive &&
          c.shiftId != shift.id &&
          c.start.isBefore(shift.end) &&
          shift.start.isBefore(c.end),
    )
    .firstOrNull;

/// Null when the user can take a place or join the waiting list.
String? signUpProblem(Shift shift, Iterable<Commitment> items, DateTime now) {
  if (!shift.start.isAfter(now)) return 'This shift has started';
  final mine = items.where((c) => c.shiftId == shift.id);
  if (mine.any((c) => c.isActive || c.status == CommitmentStatus.waiting)) {
    return 'You are already on the list';
  }
  final clash = clashWith(shift, items);
  if (clash != null) return 'Clashes with ${clash.title}';
  final sameDay = items
      .where((c) => c.isActive && c.start.isSameDay(shift.start))
      .fold<double>(0, (sum, c) => sum + c.hours);
  return sameDay + shift.hours > maxHoursPerDay
      ? 'More than ${maxHoursPerDay.round()} hours in one day is too much'
      : null;
}

/// Whether a waiting volunteer can now take a place: enough places are free
/// for everyone ahead in the line as well.
bool canClaim(Commitment waiting, Shift? shift, DateTime now) =>
    waiting.status == CommitmentStatus.waiting &&
    shift != null &&
    shift.start.isAfter(now) &&
    shift.free >= waiting.waitPosition;

/// Null when check-in is open.
String? checkInProblem(Commitment c, DateTime now) {
  if (c.status != CommitmentStatus.booked) return 'Not booked';
  if (now.isBefore(c.start.subtract(checkInLead))) {
    return 'Check-in opens 30 minutes before the start';
  }
  return now.isAfter(c.end) ? 'The shift is over' : null;
}

/// Quarter hours between check-in and [now]. Early arrival does not count;
/// staying longer does, up to two hours.
double workedHours(Commitment c, DateTime now) {
  final arrived = c.checkedInAt ?? c.start;
  final from = arrived.isBefore(c.start) ? c.start : arrived;
  final latest = c.end.add(const Duration(hours: 2));
  final to = now.isAfter(latest) ? latest : now;
  final quarters = (to.difference(from).inMinutes / 15).round();
  return (quarters < 1 ? 1 : quarters) / 4;
}

/// Hands [hours] in for review and scales the impact to match.
Commitment submit(Commitment c, double hours, DateTime now) => c.copyWith(
  hours: hours,
  status: CommitmentStatus.submitted,
  submittedAt: now,
  impact: c.hours == 0 ? 0 : c.impact / c.hours * hours,
);

bool isLateCancel(Commitment c, DateTime now) =>
    c.status == CommitmentStatus.booked &&
    c.start.difference(now) < freeCancellation;

/// Share of booked shifts the user kept. Null below three, where one miss
/// would say too much.
double? reliability(Iterable<Commitment> items) {
  final kept = items.where((c) => c.isDone && !c.isManual).length;
  final broken = items.where((c) => c.isLateCancel).length;
  final total = kept + broken;
  return total < 3 ? null : kept / total;
}

/// `2`, `2.5` or `2.25`, without trailing zeros.
String hoursText(double hours) {
  final quarters = (hours * 4).round();
  return Fmt.number(
    hours,
    decimals: quarters % 4 == 0
        ? 0
        : quarters.isEven
        ? 1
        : 2,
  );
}
