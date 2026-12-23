import 'package:skycast/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/astronomy.dart';
import '../../domain/city_weather.dart';
import '../../domain/units.dart';
import '../../domain/weather.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/active_city.dart';
import '../widgets/looks.dart';
import '../widgets/sun_arc.dart';

/// One day in detail, with a chart for any metric.
class DayPage extends StatefulWidget {
  const DayPage({
    super.key,
    required this.cityId,
    required this.date,
    this.metric = Metric.temperature,
  });

  final String cityId;
  final DateTime date;
  final Metric metric;

  @override
  State<DayPage> createState() => _DayPageState();
}

class _DayPageState extends State<DayPage> {
  late DateTime _date = widget.date;
  late Metric _metric = widget.metric;

  @override
  Widget build(BuildContext context) {
    final weather = watchWeather(context, widget.cityId);
    final units = context.select((SettingsCubit c) => c.state.units);
    final day = weather?.forecast.dayOf(_date);
    if (weather == null || day == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'No forecast for this day',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(weather.city.name)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          ChoiceChips<DateTime>(
            values: [for (final d in weather.days) d.date],
            selected: day.date,
            labelOf: (d) => Fmt.pattern('E d', d),
            onSelected: (d) => setState(() => _date = d),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 14),
                _Summary(day: day, units: units),
                const SizedBox(height: 20),
                _MetricChart(day: day, metric: _metric, units: units),
              ],
            ),
          ),
          ChoiceChips<Metric>(
            values: Metric.values,
            selected: _metric,
            labelOf: (m) => m.label,
            onSelected: (m) => setState(() => _metric = m),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader('Through the day'),
                _DayParts(weather: weather, day: day, units: units),
                const SectionHeader('Sun and moon'),
                SunCard(
                  sun: SunTimes.of(weather.city, day.date),
                  date: day.date,
                  units: units,
                  now: day.date.isSameDay(weather.local) ? weather.local : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.day, required this.units});

  final Day day;
  final Units units;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconBadge(skyIcon(day.sky), color: skyTone(context, day.sky), size: 64),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(day.sky.label, style: context.text.headlineSmall),
            Text(
              '${day.rainChance}% chance of rain, ${units.rain(day.rainMm)}',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(units.temperature(day.high), style: context.text.headlineSmall),
          Text(
            units.temperature(day.low),
            style: context.text.titleMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ],
  );
}

class _MetricChart extends StatelessWidget {
  const _MetricChart({
    required this.day,
    required this.metric,
    required this.units,
  });

  final Day day;
  final Metric metric;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final values = [for (final h in day.hours) metricValue(h, metric)];
    final peak = day.hours.reduce(
      (a, b) => metricValue(b, metric) > metricValue(a, metric) ? b : a,
    );
    final isBars = metric == Metric.rain || metric == Metric.uv;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(metricIcon(metric), color: context.colors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(metric.label, style: context.text.titleMedium),
              ),
              Text(
                values.every((v) => v == values.first)
                    ? formatMetric(values.first, metric, units)
                    : 'Peak ${formatMetric(metricValue(peak, metric), metric, units)}'
                          ' at ${units.hour(peak.time)}',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isBars)
            BarChart(
              height: 150,
              points: [
                for (final (i, v) in values.indexed)
                  ChartPoint(i % 6 == 0 ? '$i' : '', v),
              ],
            )
          else
            LineChart(
              values: values,
              height: 130,
              labels: const ['0', '6', '12', '18', '23'],
            ),
        ],
      ),
    );
  }
}

class _DayParts extends StatelessWidget {
  const _DayParts({
    required this.weather,
    required this.day,
    required this.units,
  });

  final CityWeather weather;
  final Day day;
  final Units units;

  static const _parts = [
    ('Night', 0, 6),
    ('Morning', 6, 12),
    ('Afternoon', 12, 18),
    ('Evening', 18, 24),
  ];

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, (label, from, to)) in _parts.indexed) ...[
          if (i > 0) const Divider(indent: 16),
          () {
            final part = Day(
              day.hours
                  .where((h) => h.time.hour >= from && h.time.hour < to)
                  .toList(),
            );
            final isNight = label == 'Night';
            return ListTile(
              leading: Icon(
                skyIcon(part.sky, isNight: isNight),
                color: skyTone(context, part.sky),
              ),
              title: Text(label),
              subtitle: Text(
                '${part.sky.labelAt(isNight: isNight)}, '
                'wind ${units.speed(part.windKmh)}',
              ),
              trailing: Text(
                '${units.temperature(part.low)} to '
                '${units.temperature(part.high)}',
                style: context.text.titleSmall,
              ),
            );
          }(),
        ],
      ],
    ),
  );
}
