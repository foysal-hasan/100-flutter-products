import 'package:worldclock/core/core.dart';

import '../../domain/city.dart';
import '../../domain/sun.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/analog_clock.dart';
import '../widgets/city_picker.dart';
import '../widgets/ticking.dart';
import '../widgets/world_map.dart';
import 'city_page.dart';
import 'day_night_page.dart';
import 'inbox_page.dart';
import 'settings_page.dart';

enum _Order {
  added('Newest first'),
  time('West to east'),
  name('Name');

  const _Order(this.label);

  final String label;
}

class ClocksPage extends StatefulWidget {
  const ClocksPage({super.key});

  @override
  State<ClocksPage> createState() => _ClocksPageState();
}

class _ClocksPageState extends State<ClocksPage> {
  _Order _order = _Order.added;

  Future<void> _add() async {
    final cubit = context.read<CollectionCubit<City>>();
    final city = await context.push<City>(
      CityPickerPage(
        title: 'Add city',
        hidden: {for (final city in cubit.items) city.id},
      ),
    );
    if (city != null) cubit.add(city);
  }

  List<City> _sorted(List<City> cities, DateTime utc) {
    final sorted = [...cities];
    switch (_order) {
      case _Order.added:
        break;
      case _Order.time:
        sorted.sort((a, b) => a.offsetAt(utc).compareTo(b.offsetAt(utc)));
      case _Order.name:
        sorted.sort((a, b) => a.name.compareTo(b.name));
    }
    return [
      ...sorted.where((city) => city.pinned),
      ...sorted.where((city) => !city.pinned),
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('WorldClock'),
      actions: [
        const InboxButton(),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const ProductSettingsPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
        IconButton(
          tooltip: 'Add city',
          onPressed: _add,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: Ticking(
      builder: (context, utc) => CollectionView<City>(
        empty: EmptyState(
          icon: Icons.public_off_rounded,
          title: 'No cities yet',
          message: 'Add a city to follow its local time.',
          actionLabel: 'Browse cities',
          onAction: _add,
        ),
        builder: (context, all) {
          final cities = _sorted(all, utc);
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: _HomeHero(cities: all, utc: utc),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${cities.length} cities',
                          style: context.text.titleLarge?.copyWith(
                            fontSize: 19,
                          ),
                        ),
                      ),
                      PopupMenuButton<_Order>(
                        tooltip: 'Sort cities',
                        initialValue: _order,
                        onSelected: (order) => setState(() => _order = order),
                        itemBuilder: (_) => [
                          for (final order in _Order.values)
                            PopupMenuItem(
                              value: order,
                              child: Text(order.label),
                            ),
                        ],
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Text(
                                _order.label,
                                style: context.text.labelLarge,
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.swap_vert_rounded, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisExtent: 192,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: cities.length,
                  itemBuilder: (_, i) => _CityCard(city: cities[i], utc: utc),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({required this.cities, required this.utc});

  final List<City> cities;
  final DateTime utc;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final home = prefs.home;
    final now = home.timeAt(utc);
    return AppCard(
      color: const Color(0xFF16202F),
      onTap: () => context.push<void>(const DayNightPage()),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        children: [
          WorldMap(utc: utc, cities: cities, focus: home),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      home.name,
                      style: context.text.titleMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      Fmt.weekday(now),
                      style: context.text.bodyMedium?.copyWith(
                        color: const Color(0xFFAFBBCB),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                prefs.clock(now, seconds: prefs.showSeconds),
                style: context.text.headlineLarge?.copyWith(
                  color: Colors.white,
                  fontSize: prefs.use24Hour ? 36 : 28,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CityCard extends StatelessWidget {
  const _CityCard({required this.city, required this.utc});

  final City city;
  final DateTime utc;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final time = city.timeAt(utc);
    final home = prefs.home;
    final homeTime = home.timeAt(utc);
    final days = DateTime.utc(time.year, time.month, time.day)
        .difference(DateTime.utc(homeTime.year, homeTime.month, homeTime.day))
        .inDays;
    final muted = context.colors.onSurfaceVariant;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(CityPage(cityId: city.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnalogClock(time: time, isDay: isDaylight(city, utc), size: 80),
              const Spacer(),
              if (city.pinned)
                Icon(
                  Icons.push_pin_rounded,
                  size: 18,
                  color: context.colors.tertiary,
                ),
            ],
          ),
          const Spacer(),
          Text(prefs.clock(time), style: context.text.headlineSmall),
          Text(
            city.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
          Text(
            [
              differenceLabel(city.offsetAt(utc) - home.offsetAt(utc)),
              if (days == 1) 'tomorrow',
              if (days == -1) 'yesterday',
            ].join(', '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}
