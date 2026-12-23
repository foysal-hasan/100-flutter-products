import 'package:gadgetry/core/core.dart';

import 'gadget.dart';

/// A device model the store buys back.
class TradeModel extends Entity {
  const TradeModel({
    required this.id,
    required this.name,
    required this.kind,
    required this.topValue,
  });

  @override
  final String id;
  final String name;
  final GadgetKind kind;

  /// Paid for a flawless device.
  final double topValue;

  @override
  List<Object?> get props => [id, name, kind, topValue];
}

enum DeviceCondition {
  flawless('Flawless', 'No marks at all, even up close', 1),
  good('Good', 'Light scratches you only see at an angle', 0.8),
  worn('Worn', 'Visible scratches or small dents', 0.55);

  const DeviceCondition(this.label, this.detail, this.factor);

  final String label;
  final String detail;
  final double factor;
}

/// Offer for [model], rounded down to five. A device that does not start keeps
/// a quarter of its value, a cracked screen costs 40 percent.
double tradeInValue(
  TradeModel model, {
  required DeviceCondition condition,
  required bool powersOn,
  required bool hasCrackedScreen,
}) {
  final value =
      model.topValue *
      condition.factor *
      (powersOn ? 1 : 0.25) *
      (hasCrackedScreen ? 0.6 : 1);
  return (value / 5).floor() * 5.0;
}

enum TradeInStatus {
  ready('Ready to use'),
  applied('Used'),
  expired('Expired');

  const TradeInStatus(this.label);

  final String label;
}

class TradeIn extends Entity {
  const TradeIn({
    required this.id,
    required this.modelId,
    required this.name,
    required this.kind,
    required this.condition,
    required this.value,
    required this.createdAt,
    this.orderId,
  });

  static const validity = Duration(days: 14);

  @override
  final String id;
  final String modelId;
  final String name;
  final GadgetKind kind;
  final DeviceCondition condition;
  final double value;
  final DateTime createdAt;

  /// The order it was used on.
  final String? orderId;

  DateTime get validUntil => createdAt.add(validity);

  TradeInStatus statusAt(DateTime now) => orderId != null
      ? TradeInStatus.applied
      : now.isBefore(validUntil)
      ? TradeInStatus.ready
      : TradeInStatus.expired;

  TradeIn usedOn(String? orderId) => TradeIn(
    id: id,
    modelId: modelId,
    name: name,
    kind: kind,
    condition: condition,
    value: value,
    createdAt: createdAt,
    orderId: orderId,
  );

  @override
  List<Object?> get props => [
    id,
    modelId,
    name,
    kind,
    condition,
    value,
    createdAt,
    orderId,
  ];
}
