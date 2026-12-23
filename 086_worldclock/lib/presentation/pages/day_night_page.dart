import 'package:worldclock/core/core.dart';

import '../../domain/city.dart';
import '../../domain/sun.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/ticking.dart';
import '../widgets/world_map.dart';
import 'city_page.dart';

/// Scrub two days of daylight across the globe.
class DayNightPage extends StatefulWidget {
  const DayNightPage({super.key});

  @override
  State<DayNightPage> createState() => _DayNightPageState();
}

class _DayNightPageState extends State<DayNightPage> {
  int _shift = 0;

  String get _shiftLabel {
    if (_shift == 0) return 'Now';
    final minutes = _shift.abs();
    final rest = minutes % 60;
    final span = '${minutes ~/ 60} h${rest == 0 ? '' : ' $rest min'}';
    return _shift > 0 ? '$span from now' : '$span ago';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Day and night'),
      actions: [
        if (_shift != 0)
          TextButton(
            onPressed: () => setState(() => _shift = 0),
            child: const Text('Back to now'),
          ),
      ],
    ),
    body: Ticking(
      builder: (context, now) {
        final prefs = context.prefs;
        final utc = now.add(Duration(minutes: _shift));
        final home = prefs.home;
        return CollectionView<City>(
          builder: (context, items) {
            final cities = [...items]
              ..sort((a, b) => a.offsetAt(utc).compareTo(b.offsetAt(utc)));
            final lit = cities.where((c) => isDaylight(c, utc)).length;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                AppCard(
                  color: const Color(0xFF16202F),
                  child: WorldMap(
                    utc: utc,
                    cities: cities,
                    focus: home,
                    onCityTap: (city) =>
                        context.push<void>(CityPage(cityId: city.id)),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_shiftLabel, style: context.text.titleLarge),
                          Text(
                            '${Fmt.pattern('EEE', home.timeAt(utc))} '
                            '${prefs.clock(home.timeAt(utc))} in ${home.name}',
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Pill(
                      '$lit of ${cities.length} in daylight',
                      icon: Icons.wb_sunny_rounded,
                      color: context.colors.tertiary,
                    ),
                  ],
                ),
                Slider(
                  value: _shift.toDouble(),
                  min: -24 * 60,
                  max: 24 * 60,
                  divisions: 192,
                  semanticFormatterCallback: (_) => _shiftLabel,
                  onChanged: (value) => setState(() => _shift = value.round()),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      for (final (i, city) in cities.indexed) ...[
                        if (i > 0) const Divider(indent: 56),
                        _CityRow(city: city, utc: utc),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    ),
  );
}

class _CityRow extends StatelessWidget {
  const _CityRow({required this.city, required this.utc});

  final City city;
  final DateTime utc;

  @override
  Widget build(BuildContext context) {
    final local = city.timeAt(utc);
    final isDay = isDaylight(city, utc);
    return ListTile(
      leading: Icon(
        isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
        color: isDay
            ? context.colors.tertiary
            : context.colors.onSurfaceVariant,
        size: 22,
      ),
      title: Text(city.name),
      trailing: Text(
        '${Fmt.pattern('EEE', local)} ${context.prefs.clock(local)}',
        style: context.text.titleSmall,
      ),
      onTap: () => context.push<void>(CityPage(cityId: city.id)),
    );
  }
}
