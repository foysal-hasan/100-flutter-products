import 'package:skycast/core/core.dart';

import '../../domain/city_weather.dart';
import '../../domain/units.dart';
import '../../domain/weather.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/active_city.dart';
import '../widgets/looks.dart';
import '../widgets/sky_scene.dart';
import 'add_place_page.dart';
import 'compare_page.dart';

class PlacesPage extends StatelessWidget {
  const PlacesPage({super.key});

  void _reorder(BuildContext context, List<City> saved, int from, int to) {
    final cubit = context.read<CollectionCubit<City>>();
    for (final city in reorderCities(saved, from, to)) {
      cubit.update(city);
    }
  }

  void _remove(BuildContext context, City city) {
    final cubit = context.read<CollectionCubit<City>>()
      ..update(city.copyWith(isSaved: false));
    context.showUndo('${city.name} removed', () => cubit.update(city));
  }

  void _open(BuildContext context, City city) {
    context.read<SettingsCubit>().selectCity(city.id);
    AppShell.goTo(context, 0);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Places'),
      actions: [
        IconButton(
          tooltip: 'Compare places',
          onPressed: () => context.push<void>(const ComparePage()),
          icon: const Icon(Icons.compare_arrows_rounded),
        ),
        IconButton(
          tooltip: 'Add place',
          onPressed: () => context.push<void>(const AddPlacePage()),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: 4),
      ],
    ),
    body: CollectionView<City>(
      builder: (context, cities) {
        final saved = savedCities(cities);
        final settings = context.watch<SettingsCubit>().state;
        final active = activeCity(cities, settings.cityId);
        if (saved.isEmpty) {
          return EmptyState(
            icon: Icons.add_location_alt_outlined,
            title: 'No places saved',
            message: 'Save the places you care about to see them side by side.',
            actionLabel: 'Add place',
            onAction: () => context.push<void>(const AddPlacePage()),
          );
        }
        return ReorderableListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          buildDefaultDragHandles: false,
          proxyDecorator: (child, _, _) =>
              Material(color: Colors.transparent, child: child),
          onReorderItem: (from, to) => _reorder(context, saved, from, to),
          itemCount: saved.length,
          footer: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Drag to reorder. Swipe left to remove.',
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          itemBuilder: (context, i) {
            final city = saved[i];
            return Padding(
              key: ValueKey(city.id),
              padding: const EdgeInsets.only(bottom: 12),
              child: Dismissible(
                key: ValueKey('dismiss_${city.id}'),
                direction: DismissDirection.endToStart,
                background: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 24),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      color: context.colors.error,
                    ),
                  ),
                ),
                onDismissed: (_) => _remove(context, city),
                child: _PlaceCard(
                  city: city,
                  weather: watchWeather(context, city.id),
                  units: settings.units,
                  isActive: city.id == active?.id,
                  index: i,
                  onOpen: () => _open(context, city),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    required this.city,
    required this.weather,
    required this.units,
    required this.isActive,
    required this.index,
    required this.onOpen,
  });

  final City city;
  final CityWeather? weather;
  final Units units;
  final bool isActive;
  final int index;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final w = weather;
    final small = context.text.bodySmall?.copyWith(color: Colors.white);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: skyColors(
            w?.now.sky ?? Sky.cloudy,
            isNight: w?.isNight ?? false,
          ),
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 4, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              city.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleLarge?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (isActive)
                            const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: Colors.white,
                                semanticLabel: 'Shown on the Today tab',
                              ),
                            ),
                        ],
                      ),
                      Text(
                        w == null
                            ? city.country
                            : '${units.time(w.local)}, '
                                  '${w.now.sky.labelAt(isNight: w.isNight)}',
                        style: small,
                      ),
                    ],
                  ),
                ),
                if (w != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        units.temperature(w.now.celsius),
                        style: context.text.headlineMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${units.temperature(w.today.low)} to '
                        '${units.temperature(w.today.high)}',
                        style: small,
                      ),
                    ],
                  ),
                ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(
                      Icons.drag_indicator_rounded,
                      color: Colors.white70,
                      semanticLabel: 'Drag to reorder',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
