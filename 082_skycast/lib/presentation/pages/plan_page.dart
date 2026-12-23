import 'package:skycast/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/city_weather.dart';
import '../../domain/trip.dart';
import '../../domain/units.dart';
import '../../domain/weather.dart';
import '../widgets/active_city.dart';
import '../widgets/looks.dart';
import '../widgets/sky_scene.dart';
import 'activity_form.dart';
import 'activity_page.dart';
import 'trip_form.dart';
import 'trip_page.dart';

class PlanPage extends StatelessWidget {
  const PlanPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Plan')),
    body: ActiveCity(
      builder: (context, weather, units) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          SectionHeader(
            'Best times in ${weather.city.name}',
            actionLabel: 'New',
            onAction: () => context.push<void>(const ActivityFormPage()),
            padding: const EdgeInsets.only(top: 4, bottom: 12),
          ),
          CollectionView<Activity>(
            empty: const AppCard(
              child: Text('Add an activity to find its best weather.'),
            ),
            builder: (context, activities) => Column(
              children: [
                for (final activity in activities)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ActivityRow(
                      activity: activity,
                      weather: weather,
                      units: units,
                    ),
                  ),
              ],
            ),
          ),
          SectionHeader(
            'Trips',
            actionLabel: 'New',
            onAction: () => context.push<void>(const TripFormPage()),
          ),
          CollectionView<Trip>(
            empty: const AppCard(
              child: Text('Add a trip to get its forecast and a packing list.'),
            ),
            builder: (context, trips) {
              final today = DateTime.now();
              final sorted = [...trips]
                ..sort((a, b) {
                  if (a.isPast(today) != b.isPast(today)) {
                    return a.isPast(today) ? 1 : -1;
                  }
                  return a.start.compareTo(b.start);
                });
              return Column(
                children: [
                  for (final trip in sorted)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _TripCard(trip),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );
}

/// "Today 15:00 to 17:00"
String windowLabel(TimeWindow window, DateTime local, Units units) {
  final day = dayName(window.start, local);
  return '$day ${units.time(window.start)} to ${units.time(window.end)}';
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.activity,
    required this.weather,
    required this.units,
  });

  final Activity activity;
  final CityWeather weather;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final windows = bestWindows(
      activity,
      weather.forecast,
      weather.city,
      weather.local,
    );
    // The soonest good window beats a slightly better one days away.
    final next =
        windows.where((w) => w.score >= 65).firstOrNull ?? windows.firstOrNull;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(ActivityPage(id: activity.id)),
      child: Row(
        children: [
          IconBadge(activityIcon(activity.icon)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity.name, style: context.text.titleSmall),
                Text(
                  next == null
                      ? 'No suitable time in 10 days'
                      : windowLabel(next, weather.local, units),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (next != null)
            Pill(
              scoreLabel(next.score),
              color: scoreColor(context, next.score),
            ),
        ],
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard(this.trip);

  final Trip trip;

  static String countdown(Trip trip, DateTime today) {
    if (trip.isPast(today)) return 'Finished';
    return switch (trip.daysUntil(today)) {
      <= 0 => 'Now',
      1 => 'Tomorrow',
      final days => 'In $days days',
    };
  }

  @override
  Widget build(BuildContext context) {
    final city = context.watch<CollectionCubit<City>>().byId(trip.cityId);
    final forecast = context.watch<CollectionCubit<Forecast>>().byId(
      trip.cityId,
    );
    final today = DateTime.now();
    final days = trip.covered(forecast);
    final isPast = trip.isPast(today);
    final colors = isPast
        ? const [Color(0xFF5B6475), Color(0xFF7A8496)]
        : skyColors(days.isEmpty ? Sky.partly : days.first.sky);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => context.push<void>(TripPage(id: trip.id)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.white),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trip.name,
                          style: context.text.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${city?.name ?? 'Unknown'}, '
                          '${Fmt.dayMonth(trip.start)} to '
                          '${Fmt.dayMonth(trip.end)}',
                        ),
                      ],
                    ),
                  ),
                  Text(
                    countdown(trip, today),
                    style: context.text.labelLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
