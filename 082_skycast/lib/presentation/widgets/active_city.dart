import 'package:skycast/core/core.dart';

import '../../domain/city_weather.dart';
import '../../domain/units.dart';
import '../../domain/weather.dart';
import '../cubits/settings_cubit.dart';

/// Weather of one city, or null until both city and forecast are loaded.
CityWeather? watchWeather(BuildContext context, String cityId) {
  final city = context.watch<CollectionCubit<City>>().byId(cityId);
  final forecast = context.watch<CollectionCubit<Forecast>>().byId(cityId);
  if (city == null || forecast == null) return null;
  return CityWeather(city, forecast, DateTime.now());
}

/// Builds with the selected city's weather, or prompts to add a city.
class ActiveCity extends StatelessWidget {
  const ActiveCity({super.key, required this.builder});

  final Widget Function(BuildContext context, CityWeather weather, Units units)
  builder;

  @override
  Widget build(BuildContext context) => CollectionView<City>(
    builder: (context, cities) => CollectionView<Forecast>(
      builder: (context, _) {
        final settings = context.watch<SettingsCubit>().state;
        final city = activeCity(cities, settings.cityId);
        if (city == null) {
          return EmptyState(
            icon: Icons.add_location_alt_outlined,
            title: 'No places saved',
            message: 'Add a place to see its forecast.',
            actionLabel: 'Choose places',
            onAction: () => AppShell.goTo(context, 3),
          );
        }
        final weather = watchWeather(context, city.id);
        if (weather == null) {
          return EmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'No forecast for ${city.name}',
            actionLabel: 'Choose another place',
            onAction: () => AppShell.goTo(context, 3),
          );
        }
        return builder(context, weather, settings.units);
      },
    ),
  );
}
