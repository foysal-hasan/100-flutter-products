import 'package:skycast/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/astronomy.dart';
import '../../domain/city_weather.dart';
import '../../domain/units.dart';
import '../widgets/active_city.dart';
import '../widgets/looks.dart';
import 'activity_form.dart';
import 'day_page.dart';
import 'plan_page.dart';

/// Best windows for an activity, day by day, and why.
class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final activity = context.watch<CollectionCubit<Activity>>().byId(id);
    if (activity == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'Activity removed',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(activity.name),
        actions: [
          IconButton(
            tooltip: 'Edit',
            onPressed: () =>
                context.push<void>(ActivityFormPage(activity: activity)),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ActiveCity(
        builder: (context, weather, units) {
          final windows = bestWindows(
            activity,
            weather.forecast,
            weather.city,
            weather.local,
          );
          final best = windows.isEmpty
              ? null
              : windows.reduce((a, b) => b.score > a.score ? b : a);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              if (best == null)
                AppCard(
                  child: Row(
                    children: [
                      IconBadge(activityIcon(activity.icon)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'No suitable time in ${weather.city.name} within 10 '
                          'days. Loosen the limits or try another place.',
                          style: context.text.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                )
              else
                _BestCard(
                  activity: activity,
                  window: best,
                  weather: weather,
                  units: units,
                ),
              const SectionHeader('Next 24 hours'),
              _ScoreBars(activity: activity, weather: weather, units: units),
              if (windows.isNotEmpty) const SectionHeader('Every day'),
              for (final window in windows)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(windowLabel(window, weather.local, units)),
                  subtitle: Text(_why(window, units)),
                  trailing: Pill(
                    scoreLabel(window.score),
                    color: scoreColor(context, window.score),
                  ),
                  onTap: () => context.push<void>(
                    DayPage(
                      cityId: weather.city.id,
                      date: window.start.dateOnly,
                    ),
                  ),
                ),
              const SectionHeader('Your limits'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Pill(
                    '${units.temperature(activity.minCelsius.toDouble())} to '
                    '${units.temperature(activity.maxCelsius.toDouble())}',
                    icon: Icons.thermostat_rounded,
                  ),
                  Pill(
                    'Wind to ${units.speed(activity.maxWindKmh.toDouble())}',
                    icon: Icons.air_rounded,
                  ),
                  Pill(
                    'Rain to ${activity.maxRainChance}%',
                    icon: Icons.umbrella_rounded,
                  ),
                  Pill(activity.light.label, icon: Icons.light_mode_rounded),
                  Pill('${activity.hours} h', icon: Icons.schedule_rounded),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  static String _why(TimeWindow window, Units units) {
    final hour = window.hours.first;
    return '${units.temperature(hour.celsius)}, '
        '${hour.sky.label.toLowerCase()}, wind ${units.speed(hour.windKmh)}';
  }
}

class _BestCard extends StatelessWidget {
  const _BestCard({
    required this.activity,
    required this.window,
    required this.weather,
    required this.units,
  });

  final Activity activity;
  final TimeWindow window;
  final CityWeather weather;
  final Units units;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(18),
    child: Row(
      children: [
        ProgressRing(
          value: window.score / 100,
          size: 96,
          thickness: 10,
          color: scoreColor(context, window.score),
          child: Icon(activityIcon(activity.icon), size: 36),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${scoreLabel(window.score)} conditions',
                style: context.text.titleSmall?.copyWith(
                  color: scoreColor(context, window.score),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                windowLabel(window, weather.local, units),
                style: context.text.titleLarge,
              ),
              const SizedBox(height: 2),
              Text(
                ActivityPage._why(window, units),
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ScoreBars extends StatelessWidget {
  const _ScoreBars({
    required this.activity,
    required this.weather,
    required this.units,
  });

  final Activity activity;
  final CityWeather weather;
  final Units units;

  @override
  Widget build(BuildContext context) => AppCard(
    child: BarChart(
      height: 120,
      points: [
        for (final (i, hour) in weather.upcoming.indexed)
          () {
            final score = activity.score(
              hour,
              SunTimes.of(weather.city, hour.time),
            );
            return ChartPoint(
              i % 6 == 0 ? '${hour.time.hour}' : '',
              score.toDouble(),
              color: scoreColor(context, score),
            );
          }(),
      ],
    ),
  );
}
