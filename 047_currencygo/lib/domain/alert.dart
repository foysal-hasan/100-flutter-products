import 'package:currencygo/core/core.dart';

/// Watches one unit of [from] in [to].
class RateAlert extends Entity {
  const RateAlert({
    required this.id,
    required this.from,
    required this.to,
    required this.above,
    required this.target,
    required this.created,
    this.paused = false,
  });

  @override
  final String id;
  final String from;
  final String to;

  /// Fires at or above [target] when true, at or below it otherwise.
  final bool above;
  final double target;
  final DateTime created;
  final bool paused;

  bool isReached(double rate) =>
      !paused && rate > 0 && (above ? rate >= target : rate <= target);

  /// Relative move still needed; zero once reached.
  double distance(double rate) {
    if (rate <= 0) return 0;
    final gap = above ? target / rate - 1 : 1 - target / rate;
    return gap < 0 ? 0 : gap;
  }

  /// Explains why the alert cannot be saved, or returns null.
  static String? validate({
    required String from,
    required String to,
    required double? target,
    required bool above,
    required double rate,
    required Iterable<RateAlert> existing,
    String? ignoreId,
  }) {
    if (from == to) return 'Choose two different currencies';
    if (target == null || target <= 0) return 'Enter a target rate';
    if (above ? rate >= target : rate <= target) {
      return 'The rate is already ${above ? 'above' : 'below'} this target';
    }
    final duplicate = existing.any(
      (a) =>
          a.id != ignoreId &&
          a.from == from &&
          a.to == to &&
          a.above == above &&
          a.target == target,
    );
    return duplicate ? 'You already watch this rate' : null;
  }

  RateAlert copyWith({bool? paused}) => RateAlert(
    id: id,
    from: from,
    to: to,
    above: above,
    target: target,
    created: created,
    paused: paused ?? this.paused,
  );

  @override
  List<Object?> get props => [id, from, to, above, target, created, paused];
}
