import 'package:skycast/core/core.dart';

import '../../domain/air.dart';
import '../../domain/city_weather.dart';
import '../../domain/units.dart';
import '../../domain/weather.dart';
import '../widgets/active_city.dart';
import '../widgets/air_gauge.dart';
import '../widgets/alert_tile.dart';
import '../widgets/hourly_strip.dart';
import '../widgets/sky_scene.dart';
import '../widgets/sun_arc.dart';
import 'air_page.dart';
import 'alerts_page.dart';
import 'day_page.dart';
import 'settings.dart';
import '../widgets/metric_grid.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ActiveCity(
      builder: (context, weather, units) => RefreshIndicator(
        onRefresh: context.read<CollectionCubit<Forecast>>().load,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: 384 + MediaQuery.paddingOf(context).top,
              child: SkyScene(
                sky: weather.now.sky,
                isNight: weather.isNight,
                child: _Hero(weather: weather, units: units),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: _Details(weather: weather, units: units),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.weather, required this.units});

  final CityWeather weather;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final alertCount = watchAlerts(context).length;
    final now = weather.now;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 20),
        child: DefaultTextStyle.merge(
          style: context.text.titleMedium!.copyWith(color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          weather.city.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleLarge?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${Fmt.pattern('EEEE', weather.local)}, '
                          '${units.time(weather.local)} local time',
                          style: context.text.bodySmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Alerts',
                    color: Colors.white,
                    onPressed: () => context.push<void>(const AlertsPage()),
                    icon: Badge.count(
                      count: alertCount,
                      isLabelVisible: alertCount > 0,
                      child: const Icon(Icons.notifications_outlined),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    color: Colors.white,
                    onPressed: () =>
                        context.push<void>(const WeatherSettingsPage()),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                units.temperature(now.celsius),
                style: context.text.displayLarge?.copyWith(
                  color: Colors.white,
                  fontSize: 104,
                  height: 1,
                ),
              ),
              Text(
                now.sky.labelAt(isNight: weather.isNight),
                style: context.text.headlineSmall?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Feels like ${units.temperature(now.feelsLike)}   '
                'High ${units.temperature(weather.today.high)}   '
                'Low ${units.temperature(weather.today.low)}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.weather, required this.units});

  final CityWeather weather;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final alerts = watchAlerts(context, cityId: weather.city.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(rainSummary(weather.upcoming), style: context.text.titleLarge),
        const SizedBox(height: 2),
        Text(
          advice(weather.now, weather.today),
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        for (final alert in alerts.take(2))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: AlertTile(alert, showsCity: false),
          ),
        SectionHeader(
          'Next 24 hours',
          actionLabel: 'Details',
          onAction: () => context.push<void>(
            DayPage(cityId: weather.city.id, date: weather.today.date),
          ),
        ),
        HourlyStrip(weather: weather, units: units),
        const SectionHeader('Right now'),
        MetricGrid(weather: weather, units: units),
        const SectionHeader('Air quality'),
        _AirCard(weather: weather),
        const SectionHeader('Sun and moon'),
        SunCard(
          sun: weather.sun,
          date: weather.local,
          units: units,
          now: weather.local,
        ),
      ],
    );
  }
}

class _AirCard extends StatelessWidget {
  const _AirCard({required this.weather});

  final CityWeather weather;

  @override
  Widget build(BuildContext context) {
    final index = airQualityIndex(weather.forecast.air);
    final band = AirBand.of(index);
    return AppCard(
      onTap: () => context.push<void>(AirPage(cityId: weather.city.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('$index', style: context.text.headlineSmall),
              const SizedBox(width: 10),
              Expanded(child: Text(band.label, style: context.text.titleSmall)),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          const SizedBox(height: 10),
          AirGauge(index),
          const SizedBox(height: 10),
          Text(band.advice, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}
