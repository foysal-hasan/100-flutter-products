import 'package:simmer/core/core.dart' show Equatable;

/// A countdown based on wall-clock time, so it stays right when the app is
/// in the background.
class KitchenTimer extends Equatable {
  const KitchenTimer({
    required this.id,
    required this.label,
    required this.length,
    this.endsAt,
    this.paused,
  });

  final String id;
  final String label;
  final Duration length;

  /// Set while running.
  final DateTime? endsAt;

  /// Time left while paused.
  final Duration? paused;

  bool get isRunning => endsAt != null;

  Duration leftAt(DateTime now) {
    final left = endsAt?.difference(now) ?? paused ?? length;
    return left.isNegative ? Duration.zero : left;
  }

  bool isDoneAt(DateTime now) => isRunning && leftAt(now) == Duration.zero;

  KitchenTimer start(DateTime now) => KitchenTimer(
    id: id,
    label: label,
    length: length,
    endsAt: now.add(leftAt(now) == Duration.zero ? length : leftAt(now)),
  );

  KitchenTimer pause(DateTime now) =>
      KitchenTimer(id: id, label: label, length: length, paused: leftAt(now));

  /// Adds a minute, restarting a finished timer.
  KitchenTimer extend(DateTime now) => KitchenTimer(
    id: id,
    label: label,
    length: length,
    endsAt: isRunning
        ? now.add(leftAt(now) + const Duration(minutes: 1))
        : null,
    paused: isRunning ? null : leftAt(now) + const Duration(minutes: 1),
  );

  @override
  List<Object?> get props => [id, label, length, endsAt, paused];
}
