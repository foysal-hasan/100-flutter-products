import 'package:skycast/core/core.dart';

import '../../domain/weather.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/active_city.dart';
import '../widgets/looks.dart';

class AddPlacePage extends StatefulWidget {
  const AddPlacePage({super.key});

  @override
  State<AddPlacePage> createState() => _AddPlacePageState();
}

class _AddPlacePageState extends State<AddPlacePage> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _toggle(City city) {
    final cubit = context.read<CollectionCubit<City>>();
    final last = savedCities(cubit.items).lastOrNull;
    cubit.update(
      city.copyWith(
        isSaved: !city.isSaved,
        position: (last?.position ?? -1) + 1,
      ),
    );
    context.toast('${city.name} ${city.isSaved ? 'removed' : 'added'}');
  }

  @override
  Widget build(BuildContext context) {
    final units = context.select((SettingsCubit c) => c.state.units);
    return Scaffold(
      appBar: AppBar(title: const Text('Add place')),
      body: CollectionView<City>(
        builder: (context, all) {
          final q = _query.text.trim().toLowerCase();
          final matches =
              all
                  .where(
                    (c) => '${c.name} ${c.country}'.toLowerCase().contains(q),
                  )
                  .toList()
                ..sort((a, b) => a.name.compareTo(b.name));
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: SearchField(
                  controller: _query,
                  hint: 'City or country',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Expanded(
                child: matches.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No place called "${_query.text.trim()}"',
                        message: 'Check the spelling or search by country.',
                        actionLabel: 'Clear search',
                        onAction: () => setState(_query.clear),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                        itemCount: matches.length,
                        itemBuilder: (context, i) {
                          final city = matches[i];
                          final weather = watchWeather(context, city.id);
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: weather == null
                                ? null
                                : IconBadge(
                                    skyIcon(
                                      weather.now.sky,
                                      isNight: weather.isNight,
                                    ),
                                    color: skyTone(context, weather.now.sky),
                                  ),
                            title: Text(city.name),
                            subtitle: Text(
                              weather == null
                                  ? city.country
                                  : '${city.country}, '
                                        '${units.temperature(weather.now.celsius)}',
                            ),
                            trailing: IconButton(
                              tooltip: city.isSaved
                                  ? 'Remove ${city.name}'
                                  : 'Add ${city.name}',
                              onPressed: () => _toggle(city),
                              icon: Icon(
                                city.isSaved
                                    ? Icons.check_circle_rounded
                                    : Icons.add_circle_outline_rounded,
                                color: city.isSaved
                                    ? context.colors.primary
                                    : null,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
