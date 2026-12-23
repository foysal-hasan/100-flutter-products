import 'package:pipeline_crm/core/core.dart';

enum DealStage {
  lead('Lead', 0.10, 14),
  qualified('Qualified', 0.30, 14),
  proposal('Proposal', 0.55, 10),
  negotiation('Negotiation', 0.80, 7),
  won('Won', 1, null),
  lost('Lost', 0, null);

  const DealStage(this.label, this.probability, this.idleLimit);

  final String label;

  /// Chance of closing, used to weight the forecast.
  final double probability;

  /// Days without contact before a deal in this stage counts as idle.
  final int? idleLimit;

  bool get isOpen => this != won && this != lost;

  DealStage? get next => isOpen ? DealStage.values[index + 1] : null;

  static List<DealStage> get open => values.where((s) => s.isOpen).toList();
}

enum LossReason {
  price('Price too high'),
  competitor('Chose a competitor'),
  timing('Wrong timing'),
  budget('Budget withdrawn'),
  silent('Stopped responding');

  const LossReason(this.label);

  final String label;
}

enum LeadSource {
  inbound('Inbound'),
  referral('Referral'),
  outbound('Outbound'),
  event('Event'),
  partner('Partner');

  const LeadSource(this.label);

  final String label;
}

class Deal extends Entity {
  const Deal({
    required this.id,
    required this.title,
    required this.contactId,
    required this.companyId,
    required this.ownerId,
    required this.value,
    required this.stage,
    required this.closeDate,
    required this.createdAt,
    required this.lastTouch,
    this.source = LeadSource.inbound,
    this.closedAt,
    this.lossReason,
  });

  @override
  final String id;
  final String title;
  final String contactId;
  final String companyId;
  final String ownerId;
  final double value;
  final DealStage stage;

  /// Expected close date while open.
  final DateTime closeDate;
  final DateTime createdAt;

  /// Last customer interaction or stage change.
  final DateTime lastTouch;
  final LeadSource source;
  final DateTime? closedAt;
  final LossReason? lossReason;

  double get weightedValue => value * stage.probability;

  int idleDays(DateTime now) =>
      now.dateOnly.difference(lastTouch.dateOnly).inDays;

  bool isIdle(DateTime now) {
    final limit = stage.idleLimit;
    return limit != null && idleDays(now) > limit;
  }

  bool isPastClose(DateTime now) =>
      stage.isOpen && closeDate.dateOnly.isBefore(now.dateOnly);

  /// Days from creation to closing, or null while open.
  int? get cycleDays => closedAt?.difference(createdAt).inDays;

  /// Moves to [target]. A lost deal needs a [reason]; reopening a closed deal
  /// clears its outcome.
  Deal moveTo(DealStage target, DateTime now, {LossReason? reason}) {
    if (target == DealStage.lost && reason == null) {
      throw ArgumentError('A lost deal needs a reason');
    }
    return _copy(
      stage: target,
      lastTouch: now,
      closedAt: target.isOpen ? null : now,
      lossReason: target == DealStage.lost ? reason : null,
    );
  }

  Deal touched(DateTime now) => now.isBefore(lastTouch)
      ? this
      : _copy(lastTouch: now, closedAt: closedAt, lossReason: lossReason);

  Deal withValue(double value) =>
      _copy(value: value, closedAt: closedAt, lossReason: lossReason);

  Deal withOwner(String ownerId) =>
      _copy(ownerId: ownerId, closedAt: closedAt, lossReason: lossReason);

  Deal _copy({
    String? ownerId,
    double? value,
    DealStage? stage,
    DateTime? lastTouch,
    required DateTime? closedAt,
    required LossReason? lossReason,
  }) => Deal(
    id: id,
    title: title,
    contactId: contactId,
    companyId: companyId,
    ownerId: ownerId ?? this.ownerId,
    value: value ?? this.value,
    stage: stage ?? this.stage,
    closeDate: closeDate,
    createdAt: createdAt,
    lastTouch: lastTouch ?? this.lastTouch,
    source: source,
    closedAt: closedAt,
    lossReason: lossReason,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    contactId,
    companyId,
    ownerId,
    value,
    stage,
    closeDate,
    createdAt,
    lastTouch,
    source,
    closedAt,
    lossReason,
  ];
}
