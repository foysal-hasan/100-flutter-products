import 'dart:math' as math;

import 'package:parkspot/core/core.dart';

import 'pricing.dart';

class ParkingSession extends Entity {
  const ParkingSession({
    required this.id,
    required this.lotId,
    required this.lotName,
    required this.bay,
    required this.plate,
    required this.hourlyCents,
    required this.dailyCapCents,
    required this.start,
    this.end,
    this.plannedEnd,
    this.prepaidCents = 0,
    this.hasPass = false,
    this.walletCents = 0,
    this.cardCents = 0,
    this.cardLabel = '',
    this.note = '',
  });

  @override
  final String id;
  final String lotId;
  final String lotName;
  final int bay;
  final String plate;
  final int hourlyCents;
  final int dailyCapCents;
  final DateTime start;
  final DateTime? end;

  /// When the driver expects to be back; drives the reminder.
  final DateTime? plannedEnd;

  /// Paid up front by the booking this session came from.
  final int prepaidCents;

  /// Covered by a monthly pass.
  final bool hasPass;
  final int walletCents;
  final int cardCents;
  final String cardLabel;

  /// Where the car is, in the driver's words.
  final String note;

  bool get isActive => end == null;

  Duration durationAt(DateTime now) => (end ?? now).difference(start);

  int _tariff(DateTime now) => parkingCents(
    durationAt(now),
    hourlyCents: hourlyCents,
    dailyCapCents: dailyCapCents,
  );

  /// What a finished stay would have cost without a pass.
  int get withoutPass => _tariff(end!);

  /// Full price of the stay, before anything already paid.
  int priceAt(DateTime now) =>
      hasPass ? 0 : math.max(prepaidCents, _tariff(now));

  /// Still to pay when the session ends at [now].
  int dueAt(DateTime now) => math.max(0, priceAt(now) - prepaidCents);

  bool isOverdueAt(DateTime now) =>
      isActive && plannedEnd != null && now.isAfter(plannedEnd!);

  ParkingSession finish(
    DateTime at, {
    required PaymentSplit split,
    required String cardLabel,
  }) => _with(
    end: at,
    walletCents: split.walletCents,
    cardCents: split.cardCents,
    cardLabel: split.cardCents > 0 ? cardLabel : '',
  );

  ParkingSession copyWith({DateTime? plannedEnd, String? note}) =>
      _with(plannedEnd: plannedEnd, note: note);

  ParkingSession _with({
    DateTime? end,
    DateTime? plannedEnd,
    int? walletCents,
    int? cardCents,
    String? cardLabel,
    String? note,
  }) => ParkingSession(
    id: id,
    lotId: lotId,
    lotName: lotName,
    bay: bay,
    plate: plate,
    hourlyCents: hourlyCents,
    dailyCapCents: dailyCapCents,
    start: start,
    end: end ?? this.end,
    plannedEnd: plannedEnd ?? this.plannedEnd,
    prepaidCents: prepaidCents,
    hasPass: hasPass,
    walletCents: walletCents ?? this.walletCents,
    cardCents: cardCents ?? this.cardCents,
    cardLabel: cardLabel ?? this.cardLabel,
    note: note ?? this.note,
  );

  @override
  List<Object?> get props => [
    id,
    lotId,
    lotName,
    bay,
    plate,
    hourlyCents,
    dailyCapCents,
    start,
    end,
    plannedEnd,
    prepaidCents,
    hasPass,
    walletCents,
    cardCents,
    cardLabel,
    note,
  ];
}
