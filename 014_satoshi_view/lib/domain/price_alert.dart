import 'package:satoshi_view/core/core.dart';

enum AlertKind {
  above('Rises above'),
  below('Falls below'),
  move('Moves in a day by');

  const AlertKind(this.label);

  final String label;
}

class PriceAlert extends Entity {
  const PriceAlert({
    required this.id,
    required this.coinId,
    required this.kind,
    required this.target,
    this.isEnabled = true,
    this.triggeredAt,
  });

  @override
  final String id;
  final String coinId;
  final AlertKind kind;

  /// USD price, or a percentage for [AlertKind.move].
  final double target;
  final bool isEnabled;

  /// When it last fired. A fired alert rests until it is switched on again.
  final DateTime? triggeredAt;

  bool get isWatching => isEnabled && triggeredAt == null;

  bool isReached({required double price, required double dayChange}) =>
      isWatching &&
      switch (kind) {
        AlertKind.above => price >= target,
        AlertKind.below => price <= target,
        AlertKind.move => dayChange.abs() * 100 >= target,
      };

  PriceAlert fired(DateTime at) => _copy(isEnabled, at);

  /// Switching on arms the alert again.
  PriceAlert enabled(bool value) => _copy(value, value ? null : triggeredAt);

  PriceAlert _copy(bool isEnabled, DateTime? triggeredAt) => PriceAlert(
    id: id,
    coinId: coinId,
    kind: kind,
    target: target,
    isEnabled: isEnabled,
    triggeredAt: triggeredAt,
  );

  @override
  List<Object?> get props => [id, coinId, kind, target, isEnabled, triggeredAt];
}
