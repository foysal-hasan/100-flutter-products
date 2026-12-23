import 'dart:math' as math;

import 'package:fuelmate/core/core.dart';

import '../../domain/units.dart';
import '../../domain/vehicle.dart';

/// Instrument cluster: average consumption on the dial, range on the bar.
class FuelGauge extends StatelessWidget {
  const FuelGauge({
    super.key,
    required this.per100,
    required this.range,
    required this.fullRange,
    required this.odometer,
    required this.fuel,
    required this.units,
  });

  final double? per100;
  final int? range;
  final int? fullRange;
  final int odometer;
  final FuelType fuel;
  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final value = per100;
    const dim = TextStyle(color: Color(0xFFA1A1AA), fontSize: 13);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 172,
            width: double.infinity,
            child: CustomPaint(
              painter: _GaugePainter(
                // The dial covers typical values of each energy type.
                share: value == null ? 0 : value / (fuel.isElectric ? 30 : 15),
                needle: context.colors.primary,
                warm: context.colors.tertiary,
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      value == null
                          ? '--'
                          : units
                                .consumptionFromPer100(value, fuel)
                                .toStringAsFixed(1),
                      style: context.text.displaySmall?.copyWith(
                        color: Colors.white,
                        height: 1.05,
                      ),
                    ),
                    Text('${units.consumptionUnit(fuel)} average', style: dim),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Odometer', style: dim),
                    Text(
                      units.distance(odometer),
                      style: context.text.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Range left, estimate', style: dim),
                  Text(
                    range == null ? '--' : units.distance(range!),
                    style: context.text.titleLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: range == null || fullRange == null || fullRange == 0
                ? 0
                : range! / fullRange!,
            minHeight: 7,
            borderRadius: BorderRadius.circular(7),
            color: context.colors.tertiary,
            backgroundColor: const Color(0xFF3F3F46),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.share,
    required this.needle,
    required this.warm,
  });

  final double share;
  final Color needle;
  final Color warm;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, 112);
    const radius = 108.0;
    Offset at(double turn, double r) {
      final angle = math.pi * (1 + turn);
      return center + Offset(math.cos(angle), math.sin(angle)) * r;
    }

    for (var i = 0; i <= 30; i++) {
      final t = i / 30;
      final isMajor = i % 5 == 0;
      canvas.drawLine(
        at(t, radius),
        at(t, isMajor ? radius - 17 : radius - 9),
        Paint()
          ..strokeWidth = isMajor ? 4 : 2
          ..strokeCap = StrokeCap.round
          ..color = t > 0.72
              ? needle
              : t > 0.5
              ? warm
              : const Color(0xFFD4D4D8),
      );
    }
    // A short pointer on the rim leaves the centre free for the number.
    canvas.drawLine(
      at(share.clamp(0.0, 1.0), radius - 48),
      at(share.clamp(0.0, 1.0), radius - 22),
      Paint()
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = needle,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.share != share || old.needle != needle || old.warm != warm;
}
