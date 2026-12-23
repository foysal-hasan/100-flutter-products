import 'dart:math' as math;

import 'package:brewhouse/core/core.dart' show DateOnly;

import 'pickup_order.dart';

typedef Intake = ({DateTime at, int mg, String name});

/// Estimates caffeine from collected drinks with a five hour half-life.
class CaffeineLog {
  const CaffeineLog(this.intakes);

  factory CaffeineLog.from(Iterable<PickupOrder> orders, DateTime now) =>
      CaffeineLog([
        for (final o in orders)
          if (o.stageAt(now) == OrderStage.collected)
            for (final l in o.lines)
              if (l.caffeine > 0)
                // Only one cup per line; the others are assumed to be shared.
                (at: o.collectedAt ?? o.pickupAt, mg: l.caffeine, name: l.name),
      ]);

  static const halfLifeHours = 5.0;

  /// Below this, sleep is usually not affected.
  static const sleepLevel = 50;

  final List<Intake> intakes;

  List<Intake> on(DateTime day) =>
      intakes.where((i) => i.at.isSameDay(day)).toList()
        ..sort((a, b) => a.at.compareTo(b.at));

  int totalOn(DateTime day) => on(day).fold(0, (sum, i) => sum + i.mg);

  /// Milligrams still active at [time].
  double levelAt(DateTime time) => intakes
      .where((i) => !i.at.isAfter(time))
      .fold(
        0,
        (sum, i) =>
            sum +
            i.mg *
                math.pow(
                  0.5,
                  time.difference(i.at).inMinutes / 60 / halfLifeHours,
                ),
      );

  /// When the level drops to [sleepLevel], or null when it is already there.
  DateTime? calmAt(DateTime now) {
    final level = levelAt(now);
    if (level <= sleepLevel) return null;
    final hours = halfLifeHours * math.log(level / sleepLevel) / math.ln2;
    return now.add(Duration(minutes: (hours * 60).round()));
  }
}
