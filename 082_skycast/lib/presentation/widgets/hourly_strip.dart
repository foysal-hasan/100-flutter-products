import 'package:skycast/core/core.dart';

import '../../domain/city_weather.dart';
import '../../domain/units.dart';
import 'looks.dart';

/// Scrollable 24-hour outlook with a temperature curve.
class HourlyStrip extends StatelessWidget {
  const HourlyStrip({super.key, required this.weather, required this.units});

  final CityWeather weather;
  final Units units;

  static const _column = 58.0;

  @override
  Widget build(BuildContext context) {
    final hours = weather.upcoming;
    final muted = context.text.labelMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: hours.length * _column,
          child: Column(
            children: [
              _Cells([
                for (final (i, h) in hours.indexed)
                  Text(
                    i == 0 ? 'Now' : units.hour(h.time),
                    style: i == 0
                        ? context.text.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          )
                        : muted,
                  ),
              ]),
              const SizedBox(height: 10),
              _Cells([
                for (final h in hours)
                  Icon(
                    skyIcon(h.sky, isNight: weather.isNightAt(h.time)),
                    color: skyTone(context, h.sky),
                    size: 24,
                    semanticLabel: h.sky.label,
                  ),
              ]),
              const SizedBox(height: 10),
              _Cells([
                for (final h in hours)
                  Text(
                    units.temperature(h.celsius),
                    style: context.text.titleSmall,
                  ),
              ]),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: _column / 2,
                  vertical: 6,
                ),
                child: LineChart(
                  values: [for (final h in hours) h.celsius],
                  height: 56,
                ),
              ),
              _Cells([
                for (final h in hours)
                  Text(
                    h.rainChance >= 20 ? '${h.rainChance}%' : '-',
                    style: context.text.labelMedium?.copyWith(
                      color: h.rainChance >= 20
                          ? context.colors.primary
                          : context.colors.outline,
                    ),
                  ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cells extends StatelessWidget {
  const _Cells(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final child in children) Expanded(child: Center(child: child)),
    ],
  );
}
