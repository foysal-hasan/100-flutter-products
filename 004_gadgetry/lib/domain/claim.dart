import 'package:gadgetry/core/core.dart';

import 'device.dart';

enum Issue {
  power('Does not turn on', isAccident: false),
  battery('Battery drains fast', isAccident: false),
  controls('Buttons or ports', isAccident: false),
  sound('Sound or microphone', isAccident: false),
  crackedScreen('Cracked screen', isAccident: true),
  liquid('Liquid damage', isAccident: true);

  const Issue(this.label, {required this.isAccident});

  final String label;
  final bool isAccident;
}

enum Handover {
  courier('Courier pickup', 'Tomorrow, box included'),
  store('Drop off in store', '5 Relay Street, Norwick');

  const Handover(this.label, this.detail);

  final String label;
  final String detail;
}

/// What a repair costs and why.
class Coverage extends Equatable {
  const Coverage(this.cost, this.reason);

  static const accidentFee = 49.0;

  final double cost;
  final String reason;

  bool get isFree => cost == 0;

  @override
  List<Object?> get props => [cost, reason];
}

/// Defects are free under warranty. Accidents need a Shield plan and cost a
/// fixed fee. Everything else is a quarter of the price, at least 39.
Coverage coverageFor(Device device, Issue issue, DateTime now) {
  final isCovered = device.isCoveredAt(now);
  if (isCovered && !issue.isAccident) {
    return const Coverage(0, 'Covered by your warranty');
  }
  if (isCovered && device.hasShield) {
    return const Coverage(Coverage.accidentFee, 'Shield plan, accident fee');
  }
  final quote = (device.price * 0.25).roundToDouble();
  return Coverage(
    quote < 39 ? 39 : quote,
    isCovered
        ? 'Accidents need a Shield plan'
        : 'Cover ended ${Fmt.date(device.coveredUntil)}',
  );
}

enum ClaimStage {
  received('Request received', Duration.zero),
  diagnosed('Diagnosed', Duration(days: 1)),
  repairing('In repair', Duration(days: 2)),
  ready('Repaired and on its way back', Duration(days: 5));

  const ClaimStage(this.label, this.after);

  final String label;

  /// Time from filing until this stage.
  final Duration after;
}

class Claim extends Entity {
  const Claim({
    required this.id,
    required this.deviceId,
    required this.deviceName,
    required this.issue,
    required this.description,
    required this.handover,
    required this.cost,
    required this.filedAt,
    this.withdrawnAt,
  });

  @override
  final String id;
  final String deviceId;
  final String deviceName;
  final Issue issue;
  final String description;
  final Handover handover;
  final double cost;
  final DateTime filedAt;
  final DateTime? withdrawnAt;

  bool get isWithdrawn => withdrawnAt != null;

  DateTime reachedAt(ClaimStage stage) => filedAt.add(stage.after);

  ClaimStage stageAt(DateTime now) => ClaimStage.values.lastWhere(
    (s) => !(withdrawnAt ?? now).isBefore(reachedAt(s)),
    orElse: () => .received,
  );

  bool isOpenAt(DateTime now) =>
      !isWithdrawn && stageAt(now) != ClaimStage.ready;

  /// A claim can be withdrawn until a technician has looked at the device.
  bool canWithdraw(DateTime now) =>
      !isWithdrawn && stageAt(now) == ClaimStage.received;

  Claim withdrawn(DateTime at) => Claim(
    id: id,
    deviceId: deviceId,
    deviceName: deviceName,
    issue: issue,
    description: description,
    handover: handover,
    cost: cost,
    filedAt: filedAt,
    withdrawnAt: at,
  );

  @override
  List<Object?> get props => [
    id,
    deviceId,
    deviceName,
    issue,
    description,
    handover,
    cost,
    filedAt,
    withdrawnAt,
  ];
}
