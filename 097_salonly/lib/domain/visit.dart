import 'package:salonly/core/core.dart';

enum VisitStatus {
  booked('Booked', Color(0xFFBE185D)),
  checkedIn('In the chair', Color(0xFF8B5FA8)),
  completed('Completed', Color(0xFF4D7C59)),
  cancelled('Cancelled', Color(0xFF78716C)),
  noShow('No-show', Color(0xFFB45309));

  const VisitStatus(this.label, this.color);

  final String label;
  final Color color;
}

class VisitLine extends Equatable {
  const VisitLine(this.name, this.minutes, this.cents);

  final String name;
  final int minutes;
  final int cents;

  @override
  List<Object?> get props => [name, minutes, cents];
}

class VisitEvent extends Equatable {
  const VisitEvent(this.at, this.text, {this.byStaff = false});

  final DateTime at;
  final String text;
  final bool byStaff;

  @override
  List<Object?> get props => [at, text, byStaff];
}

class Visit extends Entity {
  const Visit({
    required this.id,
    required this.clientId,
    required this.serviceId,
    required this.artistId,
    required this.start,
    required this.lines,
    this.status = VisitStatus.booked,
    this.pointsSpent = 0,
    this.rewardCents = 0,
    this.giftCode = '',
    this.giftCents = 0,
    this.tipCents = 0,
    this.feeCents = 0,
    this.pointsEarned = 0,
    this.note = '',
    this.events = const [],
  });

  @override
  final String id;
  final String clientId;
  final String serviceId;
  final String artistId;
  final DateTime start;

  /// The service first, then its extras.
  final List<VisitLine> lines;
  final VisitStatus status;
  final int pointsSpent;
  final int rewardCents;
  final String giftCode;
  final int giftCents;
  final int tipCents;

  /// Late cancellation or no-show fee.
  final int feeCents;
  final int pointsEarned;
  final String note;
  final List<VisitEvent> events;

  String get title => lines.first.name;
  int get minutes => lines.fold(0, (sum, l) => sum + l.minutes);
  DateTime get end => start.add(Duration(minutes: minutes));
  int get subtotal => lines.fold(0, (sum, l) => sum + l.cents);

  /// Paid at the salon, before the tip.
  int get dueCents => subtotal - rewardCents - giftCents;

  bool get isActive =>
      status == VisitStatus.booked || status == VisitStatus.checkedIn;

  /// Points and gift credit go back to the guest when a visit does not happen.
  bool get keepsCredit =>
      status != VisitStatus.cancelled && status != VisitStatus.noShow;

  Visit copyWith({
    String? artistId,
    DateTime? start,
    VisitStatus? status,
    int? tipCents,
    int? feeCents,
    int? pointsEarned,
    String? note,
  }) => Visit(
    id: id,
    clientId: clientId,
    serviceId: serviceId,
    artistId: artistId ?? this.artistId,
    start: start ?? this.start,
    lines: lines,
    status: status ?? this.status,
    pointsSpent: pointsSpent,
    rewardCents: rewardCents,
    giftCode: giftCode,
    giftCents: giftCents,
    tipCents: tipCents ?? this.tipCents,
    feeCents: feeCents ?? this.feeCents,
    pointsEarned: pointsEarned ?? this.pointsEarned,
    note: note ?? this.note,
    events: events,
  );

  Visit logged(DateTime at, String text, {bool byStaff = false}) => Visit(
    id: id,
    clientId: clientId,
    serviceId: serviceId,
    artistId: artistId,
    start: start,
    lines: lines,
    status: status,
    pointsSpent: pointsSpent,
    rewardCents: rewardCents,
    giftCode: giftCode,
    giftCents: giftCents,
    tipCents: tipCents,
    feeCents: feeCents,
    pointsEarned: pointsEarned,
    note: note,
    events: [
      ...events,
      VisitEvent(at, text, byStaff: byStaff),
    ],
  );

  @override
  List<Object?> get props => [
    id,
    clientId,
    serviceId,
    artistId,
    start,
    lines,
    status,
    pointsSpent,
    rewardCents,
    giftCode,
    giftCents,
    tipCents,
    feeCents,
    pointsEarned,
    note,
    events,
  ];
}

/// Changes free of charge until a day ahead; guests cannot move a visit in the
/// last four hours.
abstract final class VisitPolicy {
  static const freeUntil = Duration(hours: 24);
  static const moveUntil = Duration(hours: 4);
  static const lateFeeShare = 0.5;
  static const noShowGrace = Duration(minutes: 15);

  /// Null when the visit can no longer be cancelled, otherwise the fee.
  static int? cancelFee(Visit v, DateTime now, {bool staff = false}) {
    if (v.status != VisitStatus.booked) return null;
    if (staff) return 0;
    if (!v.start.isAfter(now)) return null;
    return v.start.difference(now) >= freeUntil
        ? 0
        : (v.subtotal * lateFeeShare).round();
  }

  static bool canMove(Visit v, DateTime now, {bool staff = false}) =>
      v.status == VisitStatus.booked &&
      (staff || v.start.difference(now) >= moveUntil);

  static bool canMarkNoShow(Visit v, DateTime now) =>
      v.status == VisitStatus.booked && now.isAfter(v.start.add(noShowGrace));
}

/// Time an artist is not bookable, for example leave or training.
class TimeBlock extends Entity {
  const TimeBlock({
    required this.id,
    required this.artistId,
    required this.start,
    required this.end,
    required this.reason,
  });

  @override
  final String id;
  final String artistId;
  final DateTime start;
  final DateTime end;
  final String reason;

  @override
  List<Object?> get props => [id, artistId, start, end, reason];
}

/// A guest waiting for a free time on a full day.
class WaitlistEntry extends Entity {
  const WaitlistEntry({
    required this.id,
    required this.serviceId,
    required this.artistId,
    required this.day,
  });

  @override
  final String id;
  final String serviceId;

  /// Empty accepts any artist.
  final String artistId;
  final DateTime day;

  @override
  List<Object?> get props => [id, serviceId, artistId, day];
}
