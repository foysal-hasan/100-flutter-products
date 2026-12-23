import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';
import '../widgets/city_map.dart';

/// Searches saved places and the city directory. Returns the chosen [Place].
class PlacePickerPage extends StatefulWidget {
  const PlacePickerPage({
    super.key,
    required this.title,
    this.allowCurrent = false,
  });

  final String title;

  /// Offers the current location, for pickups.
  final bool allowCurrent;

  @override
  State<PlacePickerPage> createState() => _PlacePickerPageState();
}

class _PlacePickerPageState extends State<PlacePickerPage> {
  static const _all = 'All';

  String _query = '';
  String _category = _all;

  Future<void> _onMap() async {
    final place = await context.push<Place>(const MapPickPage());
    if (place != null && mounted) context.pop(place);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final saved = context.watch<CollectionCubit<Place>>().items.where(
      (p) => '${p.name} ${p.address}'.toLowerCase().contains(
        _query.trim().toLowerCase(),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: CollectionView<Landmark>(
        builder: (context, landmarks) {
          final categories = {_all, ...landmarks.map((l) => l.category)};
          final results =
              landmarks
                  .where(
                    (l) =>
                        l.matches(_query) &&
                        (_category == _all || l.category == _category),
                  )
                  .map((l) => l.place)
                  .toList()
                ..sort(
                  (a, b) => Place.pickup
                      .distanceTo(a)
                      .compareTo(Place.pickup.distanceTo(b)),
                );
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: SearchField(
                  hint: 'Place, street or category',
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              ChoiceChips<String>(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                values: categories.toList(),
                selected: _category,
                onSelected: (v) => setState(() => _category = v),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    if (widget.allowCurrent)
                      RowTile(
                        leading: IconBadge(
                          Icons.my_location_rounded,
                          color: context.colors.tertiary,
                        ),
                        title: Place.pickup.name,
                        subtitle: Place.pickup.address,
                        onTap: () => context.pop(Place.pickup),
                      ),
                    RowTile(
                      leading: const IconBadge(Icons.map_outlined),
                      title: 'Choose on the map',
                      subtitle: 'Drop a pin on any street corner',
                      onTap: _onMap,
                    ),
                    if (_category == _all && saved.isNotEmpty) ...[
                      const SectionHeader(
                        'Saved',
                        padding: EdgeInsets.only(top: 16, bottom: 2),
                      ),
                      for (final p in saved)
                        _Result(
                          place: p,
                          icon: placeIcon(p.kind),
                          distance: settings.distance(
                            Place.pickup.distanceTo(p),
                          ),
                        ),
                    ],
                    const SectionHeader(
                      'Around the city',
                      padding: EdgeInsets.only(top: 16, bottom: 2),
                    ),
                    if (results.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'Nothing matches "${_query.trim()}". Try a street '
                          'name or drop a pin.',
                          style: context.text.bodyLarge,
                        ),
                      ),
                    for (final p in results)
                      _Result(
                        place: p,
                        icon: Icons.place_outlined,
                        distance: settings.distance(Place.pickup.distanceTo(p)),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.place,
    required this.icon,
    required this.distance,
  });

  final Place place;
  final IconData icon;
  final String distance;

  @override
  Widget build(BuildContext context) => RowTile(
    leading: IconBadge(icon),
    title: place.name,
    subtitle: place.address,
    trailing: Text(
      distance,
      style: context.text.labelMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
    onTap: () => context.pop(place),
  );
}

/// Full-screen map where a tap drops a pin on the nearest corner.
class MapPickPage extends StatefulWidget {
  const MapPickPage({super.key});

  @override
  State<MapPickPage> createState() => _MapPickPageState();
}

class _MapPickPageState extends State<MapPickPage> {
  Place? _pin;

  void _drop(double x, double y) {
    final known = context
        .read<CollectionCubit<Landmark>>()
        .items
        .where((l) => l.place.x == x && l.place.y == y)
        .firstOrNull
        ?.place;
    setState(
      () => _pin = Place(
        id: newId(),
        name: known == null ? 'Dropped pin' : 'Near ${known.name}',
        address: known?.address ?? 'Harbour Street corner',
        x: x,
        y: y,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Drop a pin')),
    body: Column(
      children: [
        Expanded(
          child: CityMap(
            route: const [Place.pickup],
            pins: [?_pin],
            onTap: _drop,
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RowTile(
                  padding: EdgeInsets.zero,
                  leading: const IconBadge(Icons.push_pin_outlined),
                  title: _pin?.name ?? 'Tap a street corner',
                  subtitle: _pin?.address ?? 'The green dot is you',
                ),
                const SizedBox(height: Gap.lg),
                FilledButton(
                  onPressed: _pin == null ? null : () => context.pop(_pin),
                  child: const Text('Use this spot'),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
