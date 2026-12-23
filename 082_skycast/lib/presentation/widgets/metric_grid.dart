import 'package:skycast/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/city_weather.dart';
import '../../domain/units.dart';
import '../pages/day_page.dart';
import 'looks.dart';

class MetricGrid extends StatelessWidget {
  const MetricGrid({super.key, required this.weather, required this.units});

  final CityWeather weather;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final now = weather.now;
    return GridView(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 104,
      ),
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final (metric, note) in [
          (Metric.wind, 'Up to ${units.speed(weather.today.windKmh)} today'),
          (
            Metric.humidity,
            now.humidity >= 70
                ? 'Feels damp'
                : now.humidity < 35
                ? 'Dry air'
                : 'Comfortable',
          ),
          (Metric.uv, 'Peaks at ${weather.today.uv} today'),
          (Metric.rain, '${units.rain(weather.today.rainMm)} today'),
        ])
          MetricTile(
            metric: metric,
            value: formatMetric(metricValue(now, metric), metric, units),
            note: note,
            onTap: () => context.push<void>(
              DayPage(
                cityId: weather.city.id,
                date: weather.today.date,
                metric: metric,
              ),
            ),
          ),
      ],
    );
  }
}

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.metric,
    required this.value,
    required this.note,
    required this.onTap,
  });

  final Metric metric;
  final String value;
  final String note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(metricIcon(metric), size: 18, color: context.colors.primary),
              const SizedBox(width: 6),
              Expanded(child: Text(metric.label, style: muted)),
            ],
          ),
          const Spacer(),
          FittedBox(child: Text(value, style: context.text.titleLarge)),
          Text(
            note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        ],
      ),
    );
  }
}
