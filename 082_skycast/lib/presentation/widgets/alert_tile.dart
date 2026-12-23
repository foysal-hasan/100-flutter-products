import 'package:skycast/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/city_weather.dart';
import '../../domain/units.dart';
import '../../domain/weather.dart';
import '../cubits/settings_cubit.dart';
import '../pages/alert_page.dart';
import 'active_city.dart';
import 'looks.dart';

/// Undismissed alerts for all saved places, or only for [cityId].
List<WeatherAlert> watchAlerts(BuildContext context, {String? cityId}) {
  final settings = context.watch<SettingsCubit>().state;
  final forecasts = context.watch<CollectionCubit<Forecast>>();
  final now = DateTime.now();
  return [
    for (final city in savedCities(
      context.watch<CollectionCubit<City>>().items,
    ))
      if (cityId == null || city.id == cityId)
        if (forecasts.byId(city.id) case final forecast?)
          ...findAlerts(
            forecast,
            city.localTime(now),
            days: settings.alertDays,
          ).where((a) => !settings.dismissed.contains(a.id)),
  ];
}

/// "today 14:00 to 18:00" or "Fri 14:00 to Sat 02:00".
String alertPeriod(WeatherAlert alert, CityWeather weather, Units units) {
  String day(DateTime d) => d.isSameDay(weather.local)
      ? 'today'
      : d.isSameDay(
          DateTime(
            weather.local.year,
            weather.local.month,
            weather.local.day + 1,
          ),
        )
      ? 'tomorrow'
      : Fmt.pattern('EEEE', d);
  if (alert.to.difference(alert.from).inHours == 24 && alert.from.hour == 0) {
    return 'all day ${day(alert.from)}';
  }
  final from = '${day(alert.from)} ${units.time(alert.from)}';
  final sameDay = alert.from.isSameDay(alert.to);
  return '$from to ${sameDay ? '' : '${day(alert.to)} '}${units.time(alert.to)}';
}

Color alertColor(WeatherAlert alert) =>
    alert.isSevere ? const Color(0xFFC02626) : const Color(0xFFB45309);

class AlertTile extends StatelessWidget {
  const AlertTile(this.alert, {super.key, this.showsCity = true});

  final WeatherAlert alert;
  final bool showsCity;

  @override
  Widget build(BuildContext context) {
    final weather = watchWeather(context, alert.cityId);
    if (weather == null) return const SizedBox.shrink();
    final units = context.select((SettingsCubit c) => c.state.units);
    final period = alertPeriod(alert, weather, units);
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(AlertPage(alert: alert)),
      child: Row(
        children: [
          IconBadge(hazardIcon(alert.hazard), color: alertColor(alert)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showsCity
                      ? '${alert.hazard.label}, ${weather.city.name}'
                      : alert.hazard.label,
                  style: context.text.titleSmall,
                ),
                Text(
                  '${period[0].toUpperCase()}${period.substring(1)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
