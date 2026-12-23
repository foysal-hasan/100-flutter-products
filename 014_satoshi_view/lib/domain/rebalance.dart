import 'package:satoshi_view/core/core.dart';

/// Desired share of one coin in the portfolio; the id is the coin symbol.
class Target extends Entity {
  const Target({required this.id, required this.percent});

  @override
  final String id;
  final int percent;

  @override
  List<Object?> get props => [id, percent];
}

/// What to do with one coin to reach its target.
class RebalanceStep {
  const RebalanceStep({
    required this.coinId,
    required this.current,
    required this.target,
    required this.trade,
  });

  final String coinId;

  /// Shares from 0 to 1.
  final double current;
  final double target;

  /// USD to buy, negative to sell.
  final double trade;

  double get drift => current - target;
}

/// Compares holdings worth [values] with [targets]. Coins within [tolerance]
/// of their target need no trade. Coins without a target count as zero.
List<RebalanceStep> rebalance({
  required Map<String, double> values,
  required Iterable<Target> targets,
  double tolerance = 0.03,
}) {
  final total = values.values.fold<double>(0, (s, v) => s + v);
  if (total <= 0) return const [];
  final wanted = {for (final t in targets) t.id: t.percent / 100};
  return [
    for (final id in {...values.keys, ...wanted.keys})
      () {
        final current = (values[id] ?? 0) / total;
        final target = wanted[id] ?? 0;
        final isClose = (current - target).abs() < tolerance;
        return RebalanceStep(
          coinId: id,
          current: current,
          target: target,
          trade: isClose ? 0 : ((target - current) * total * 100).round() / 100,
        );
      }(),
  ]..sort((a, b) => b.drift.abs().compareTo(a.drift.abs()));
}
