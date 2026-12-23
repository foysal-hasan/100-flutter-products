import 'dart:math' as math;

import 'package:skycast/core/core.dart';

import '../../domain/city_weather.dart';
import '../../domain/units.dart';
import '../../domain/weather.dart';
import '../widgets/active_city.dart';
import '../widgets/looks.dart';
import 'day_page.dart';

class WeekPage extends StatelessWidget {
  const WeekPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('10-day forecast')),
    body: ActiveCity(
      builder: (context, weather, units) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _Outlook(weather: weather, units: units),
          const SizedBox(height: 16),
          DayList(weather: weather, units: units, days: weather.days),
          if (weather.days.any((d) => d.rainMm >= 0.1)) ...[
            const SectionHeader('Rain by day'),
            AppCard(
              child: BarChart(
                height: 150,
                color: const Color(0xFF3B82F6),
                points: [
                  for (final day in weather.days)
                    ChartPoint(
                      Fmt.pattern('E', day.date).substring(0, 2),
                      day.rainMm,
                    ),
                ],
                format: (v) => v < 0.05
                    ? '0'
                    : units.inches
                    ? (v / 25.4).toStringAsFixed(1)
                    : '${v.round()}',
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Names the warmest and driest days so nobody has to compare rows.
class _Outlook extends StatelessWidget {
  const _Outlook({required this.weather, required this.units});

  final CityWeather weather;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final days = weather.days;
    final warmest = days.reduce((a, b) => b.high > a.high ? b : a);
    final wet = days.where((d) => d.rainMm >= 1).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(weather.city.name, style: context.text.headlineMedium),
        Text(
          'Warmest: ${dayName(warmest.date, weather.local)} at '
          '${units.temperature(warmest.high)}. '
          '${wet == 0
              ? 'No rain in sight.'
              : wet == 1
              ? 'One wet day.'
              : '$wet wet days.'}',
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Days with low-to-high ranges on a shared scale. Tapping opens the day.
class DayList extends StatelessWidget {
  const DayList({
    super.key,
    required this.weather,
    required this.units,
    required this.days,
  });

  final CityWeather weather;
  final Units units;
  final List<Day> days;

  @override
  Widget build(BuildContext context) {
    final low = days.map((d) => d.low).reduce(math.min);
    final high = days.map((d) => d.high).reduce(math.max);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            for (final day in days)
              InkWell(
                onTap: () => context.push<void>(
                  DayPage(cityId: weather.city.id, date: day.date),
                ),
                child: _DayRow(
                  day: day,
                  isToday: day.date.isSameDay(weather.local),
                  units: units,
                  weekLow: low,
                  weekHigh: high,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.isToday,
    required this.units,
    required this.weekLow,
    required this.weekHigh,
  });

  final Day day;
  final bool isToday;
  final Units units;
  final double weekLow;
  final double weekHigh;

  @override
  Widget build(BuildContext context) {
    final range = math.max(1.0, weekHigh - weekLow);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 16),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(
              isToday ? 'Today' : Fmt.pattern('E', day.date),
              style: context.text.titleSmall,
            ),
          ),
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Icon(
                  skyIcon(day.sky),
                  color: skyTone(context, day.sky),
                  semanticLabel: day.sky.label,
                ),
                if (day.rainChance >= 30)
                  Text(
                    '${day.rainChance}%',
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              units.temperature(day.low),
              textAlign: TextAlign.end,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                children: [
                  Container(
                    height: 7,
                    decoration: BoxDecoration(
                      color: context.colors.outlineVariant,
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  Container(
                    height: 7,
                    margin: EdgeInsets.only(
                      left: box.maxWidth * (day.low - weekLow) / range,
                      right: box.maxWidth * (weekHigh - day.high) / range,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B82F6), Color(0xFFFBBF24)],
                      ),
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 42,
            child: Text(
              units.temperature(day.high),
              textAlign: TextAlign.end,
              style: context.text.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
