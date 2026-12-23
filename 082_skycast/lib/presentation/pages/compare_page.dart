import 'package:skycast/core/core.dart';

import '../../domain/air.dart';
import '../../domain/city_weather.dart';
import '../../domain/units.dart';
import '../../domain/weather.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/active_city.dart';
import '../widgets/looks.dart';

/// Two places side by side, now and over the coming days.
class ComparePage extends StatefulWidget {
  const ComparePage({super.key});

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  String? _leftId;
  String? _rightId;

  @override
  Widget build(BuildContext context) {
    final cities = savedCities(context.watch<CollectionCubit<City>>().items);
    final units = context.select((SettingsCubit c) => c.state.units);
    if (cities.length < 2) {
      return Scaffold(
        appBar: AppBar(title: const Text('Compare')),
        body: const EmptyState(
          icon: Icons.compare_arrows_rounded,
          title: 'Save two places first',
        ),
      );
    }
    final leftId = _leftId ?? cities[0].id;
    final rightId = _rightId ?? cities[1].id;
    final left = watchWeather(context, leftId);
    final right = watchWeather(context, rightId);
    return Scaffold(
      appBar: AppBar(title: const Text('Compare')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: _Picker(
                  cities: cities,
                  selected: leftId,
                  onChanged: (id) => setState(() => _leftId = id),
                ),
              ),
              IconButton(
                tooltip: 'Swap places',
                onPressed: () => setState(() {
                  _leftId = rightId;
                  _rightId = leftId;
                }),
                icon: const Icon(Icons.swap_horiz_rounded),
              ),
              Expanded(
                child: _Picker(
                  cities: cities,
                  selected: rightId,
                  onChanged: (id) => setState(() => _rightId = id),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (left != null && right != null) ...[
            _Difference(left: left, right: right, units: units),
            const SizedBox(height: 16),
            _NowTable(left: left, right: right, units: units),
            const SectionHeader('Coming days'),
            _DaysTable(left: left, right: right, units: units),
          ],
        ],
      ),
    );
  }
}

class _Picker extends StatelessWidget {
  const _Picker({
    required this.cities,
    required this.selected,
    required this.onChanged,
  });

  final List<City> cities;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    key: ValueKey(selected),
    initialValue: selected,
    isExpanded: true,
    items: [
      for (final city in cities)
        DropdownMenuItem(
          value: city.id,
          child: Text(city.name, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (id) => onChanged(id!),
  );
}

class _Difference extends StatelessWidget {
  const _Difference({
    required this.left,
    required this.right,
    required this.units,
  });

  final CityWeather left;
  final CityWeather right;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final gap =
        (units.convertTemperature(left.now.celsius).round() -
                units.convertTemperature(right.now.celsius).round())
            .abs();
    final warmer = left.now.celsius >= right.now.celsius ? left : right;
    final minutes = right.city.offsetMinutes - left.city.offsetMinutes;
    final hours = (minutes.abs() / 60).toString().replaceAll('.0', '');
    return Text(
      left.city.id == right.city.id
          ? 'Choose two different places.'
          : '${gap == 0 ? 'Equally warm' : '${warmer.city.name} is $gap° warmer'}. '
                '${minutes == 0 ? 'Same time zone.' : '${right.city.name} is $hours h '
                          '${minutes > 0 ? 'ahead' : 'behind'}.'}',
      style: context.text.titleMedium,
      textAlign: TextAlign.center,
    );
  }
}

class _NowTable extends StatelessWidget {
  const _NowTable({
    required this.left,
    required this.right,
    required this.units,
  });

  final CityWeather left;
  final CityWeather right;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String Function(CityWeather w))>[
      ('Local time', (w) => units.time(w.local)),
      ('Sky', (w) => w.now.sky.labelAt(isNight: w.isNight)),
      ('Temperature', (w) => units.temperature(w.now.celsius)),
      ('Feels like', (w) => units.temperature(w.now.feelsLike)),
      ('Wind', (w) => units.speed(w.now.windKmh)),
      ('Humidity', (w) => '${w.now.humidity}%'),
      (
        'Daylight',
        (w) =>
            '${w.sun.dayLength.inHours} h ${w.sun.dayLength.inMinutes % 60} min',
      ),
      ('Air index', (w) => '${airQualityIndex(w.forecast.air)}'),
    ];
    return Card(
      child: Column(
        children: [
          for (final (i, (label, value)) in rows.indexed) ...[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value(left),
                      textAlign: TextAlign.center,
                      style: context.text.titleSmall,
                    ),
                  ),
                  SizedBox(
                    width: 92,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      value(right),
                      textAlign: TextAlign.center,
                      style: context.text.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DaysTable extends StatelessWidget {
  const _DaysTable({
    required this.left,
    required this.right,
    required this.units,
  });

  final CityWeather left;
  final CityWeather right;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final count = left.days.length < right.days.length
        ? left.days.length
        : right.days.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            for (var i = 0; i < count && i < 7; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(child: _DayCell(left.days[i], units)),
                    SizedBox(
                      width: 60,
                      child: Text(
                        Fmt.pattern('E', left.days[i].date),
                        textAlign: TextAlign.center,
                        style: context.text.bodySmall,
                      ),
                    ),
                    Expanded(child: _DayCell(right.days[i], units)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell(this.day, this.units);

  final Day day;
  final Units units;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(
        skyIcon(day.sky),
        size: 22,
        color: skyTone(context, day.sky),
        semanticLabel: day.sky.label,
      ),
      const SizedBox(width: 10),
      Text(
        '${units.temperature(day.low)} / ${units.temperature(day.high)}',
        style: context.text.titleSmall,
      ),
    ],
  );
}
