import 'package:skycast/core/core.dart';

import '../../domain/air.dart';
import '../widgets/active_city.dart';
import '../widgets/air_gauge.dart';
import '../widgets/looks.dart';

/// Air quality index, pollutants and pollen.
class AirPage extends StatelessWidget {
  const AirPage({super.key, required this.cityId});

  final String cityId;

  @override
  Widget build(BuildContext context) {
    final weather = watchWeather(context, cityId);
    if (weather == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.masks_outlined,
          title: 'No air data here',
        ),
      );
    }
    final air = weather.forecast.air;
    final index = airQualityIndex(air);
    final band = AirBand.of(index);
    return Scaffold(
      appBar: AppBar(title: Text('Air in ${weather.city.name}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ProgressRing(
                  value: index / 300,
                  size: 168,
                  thickness: 16,
                  color: airColor(band),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$index', style: context.text.displayMedium),
                      Text('index', style: context.text.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(band.label, style: context.text.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  band.advice,
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                AirGauge(index),
              ],
            ),
          ),
          const SectionHeader('Pollutants'),
          Card(
            child: Column(
              children: [
                // Limits are WHO 24-hour guideline values, 8-hour for ozone.
                _Pollutant('Fine particles, PM2.5', air.pm25, 15),
                const Divider(indent: 16),
                _Pollutant('Coarse particles, PM10', air.pm10, 45),
                const Divider(indent: 16),
                _Pollutant('Ozone', air.ozone, 100),
                const Divider(indent: 16),
                _Pollutant('Nitrogen dioxide', air.nitrogen, 25),
              ],
            ),
          ),
          const SectionHeader('Pollen'),
          AppCard(
            child: Row(
              children: [
                const IconBadge(
                  Icons.local_florist_rounded,
                  color: Color(0xFF3F7D20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    pollenLabel(air.pollen),
                    style: context.text.titleMedium,
                  ),
                ),
                for (var i = 1; i <= 4; i++)
                  Container(
                    width: 18,
                    height: 8,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color: i <= air.pollen
                          ? const Color(0xFF5B9C36)
                          : context.colors.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pollutant extends StatelessWidget {
  const _Pollutant(this.name, this.value, this.guideline);

  final String name;
  final double value;
  final double guideline;

  @override
  Widget build(BuildContext context) {
    final isOver = value > guideline;
    final tone = toneOf(
      context,
      isOver ? const Color(0xFFB45309) : const Color(0xFF15803D),
    );
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(name, style: context.text.titleSmall)),
              Text('${value.round()} µg/m³', style: context.text.titleSmall),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (value / guideline / 2).clamp(0, 1),
            minHeight: 6,
            color: tone,
            backgroundColor: context.colors.outlineVariant,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(height: 6),
          Text(
            isOver
                ? '${(value / guideline).toStringAsFixed(1)} times the '
                      'guideline of ${guideline.round()}'
                : 'Within the guideline of ${guideline.round()}',
            style: context.text.bodySmall?.copyWith(color: tone),
          ),
        ],
      ),
    );
  }
}
