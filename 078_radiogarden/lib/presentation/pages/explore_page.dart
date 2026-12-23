import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../../domain/station_query.dart';
import '../cubits/air_actions.dart';
import '../widgets/now_playing_bar.dart';
import '../widgets/station_tile.dart';
import '../widgets/world_map.dart';
import 'station_form_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _search = TextEditingController();
  StationQuery _query = const StationQuery();
  String _cityId = 'Lisbon';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() => _query = StationQuery(sort: _query.sort));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Explore'),
      actions: [
        PopupMenuButton<StationSort>(
          tooltip: 'Sort stations',
          icon: const Icon(Icons.swap_vert_rounded),
          initialValue: _query.sort,
          onSelected: (sort) =>
              setState(() => _query = _query.copyWith(sort: sort)),
          itemBuilder: (_) => [
            for (final sort in StationSort.values)
              PopupMenuItem(value: sort, child: Text(sort.label)),
          ],
        ),
        IconButton(
          tooltip: 'Add a station',
          onPressed: () => context.push<void>(const StationFormPage()),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    bottomNavigationBar: const NowPlayingBar(),
    body: CollectionView<Station>(
      builder: (context, stations) {
        final air = context.watchAir();
        final city = air.city(_cityId) ?? air.cities.firstOrNull;
        final shown = _query.apply(stations);
        final genres = {for (final s in stations) s.genre}.toList()..sort();
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: SearchField(
                controller: _search,
                hint: 'Station, city, genre or frequency',
                onChanged: (v) =>
                    setState(() => _query = _query.copyWith(text: v)),
              ),
            ),
            ChoiceChips<String?>(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              values: [null, ...genres],
              selected: _query.genre,
              labelOf: (g) =>
                  g ?? (_query.text.isEmpty ? 'World map' : 'All genres'),
              onSelected: (g) =>
                  setState(() => _query = _query.copyWith(genre: () => g)),
            ),
            if (!_query.isActive) ...[
              const SizedBox(height: 10),
              WorldMap(
                cities: air.cities,
                selected: city,
                onSelected: (c) => setState(() => _cityId = c.id),
              ),
              if (city != null) _CityCard(air: air, city: city),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    _query.isActive
                        ? '${shown.length} found'
                        : 'All ${stations.length} stations',
                  ),
                  if (shown.isEmpty)
                    EmptyState(
                      icon: Icons.wifi_tethering_off_rounded,
                      title: 'No signal found',
                      message: 'Nothing matches. Check the spelling or genre.',
                      actionLabel: 'Clear filters',
                      onAction: _clear,
                    ),
                  for (final station in shown) StationTile(station: station),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _CityCard extends StatelessWidget {
  const _CityCard({required this.air, required this.city});

  final Airwaves air;
  final City city;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final local = air.stations.where((s) => s.city == city.id).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(city.id, style: context.text.titleLarge),
                      Text(
                        city.country,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  city.isNight(now)
                      ? Icons.dark_mode_rounded
                      : Icons.wb_sunny_rounded,
                  size: 20,
                  color: context.colors.tertiary,
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Text(
                    Fmt.time(city.localTime(now)),
                    style: context.text.titleLarge,
                  ),
                ),
              ],
            ),
            if (local.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No stations here yet'),
              ),
            for (final station in local) StationTile(station: station),
          ],
        ),
      ),
    );
  }
}
