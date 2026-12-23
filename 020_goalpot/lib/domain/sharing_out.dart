import 'dart:math' as math;

import 'goal.dart';
import 'money.dart';

enum ShareMode {
  need('By need', 'More for pots that need more each month'),
  equal('Equally', 'The same for every pot'),
  priority('In order', 'Fill the first pot, then the next');

  const ShareMode(this.label, this.hint);

  final String label;
  final String hint;
}

/// Shares [amount] over unfinished [pots] to the cent, never past a target.
/// What does not fit is returned as [rest].
({Map<String, double> parts, double rest}) shareOut(
  double amount,
  List<GoalProgress> pots,
  ShareMode mode,
) {
  final open = pots.where((p) => p.goal.isActive && !p.isComplete).toList()
    ..sort((a, b) => a.goal.priority.compareTo(b.goal.priority));
  final parts = {for (final p in open) p.goal.id: 0.0};
  double room(GoalProgress p) => roundCents(p.remaining - parts[p.goal.id]!);
  var left = roundCents(amount);
  void give(GoalProgress p, double value) {
    final part = roundCents(math.min(value, math.min(room(p), left)));
    parts[p.goal.id] = roundCents(parts[p.goal.id]! + part);
    left = roundCents(left - part);
  }

  if (mode != ShareMode.priority) {
    // Pots that fill up free money for the others, so go round again.
    for (var round = 0; round < open.length && left > 0; round++) {
      final hungry = open.where((p) => room(p) > 0).toList();
      if (hungry.isEmpty) break;
      double weight(GoalProgress p) =>
          mode == ShareMode.equal ? 1 : math.max(0.01, p.neededPerMonth);
      final total = hungry.fold<double>(0, (sum, p) => sum + weight(p));
      final pool = left;
      for (final p in hungry) {
        give(p, (pool * weight(p) / total * 100).floor() / 100);
      }
    }
  }
  // Priority mode, and the last cents of the other modes.
  for (final p in open) {
    give(p, left);
  }
  return (parts: parts, rest: left);
}
