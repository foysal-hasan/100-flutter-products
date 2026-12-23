import 'package:skycast/core/core.dart';

import '../../domain/units.dart';
import '../cubits/settings_cubit.dart';

class WeatherSettingsPage extends StatelessWidget {
  const WeatherSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SettingsCubit>();
    final units = cubit.state.units;
    return SettingsPage(
      appName: 'SkyCast',
      sections: [
        SettingsSection(
          title: 'Units',
          children: [
            _Choice<bool>(
              title: 'Temperature',
              options: const {false: '°C', true: '°F'},
              selected: units.fahrenheit,
              onSelected: (v) => cubit.setUnits(units.copyWith(fahrenheit: v)),
            ),
            _Choice<WindUnit>(
              title: 'Wind',
              options: {for (final u in WindUnit.values) u: u.label},
              selected: units.wind,
              onSelected: (v) => cubit.setUnits(units.copyWith(wind: v)),
            ),
            _Choice<bool>(
              title: 'Rain',
              options: const {false: 'mm', true: 'in'},
              selected: units.inches,
              onSelected: (v) => cubit.setUnits(units.copyWith(inches: v)),
            ),
            _Choice<bool>(
              title: 'Clock',
              options: const {false: '24 h', true: '12 h'},
              selected: units.twelveHour,
              onSelected: (v) => cubit.setUnits(units.copyWith(twelveHour: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Warnings',
          children: [
            _Choice<int>(
              title: 'Look ahead',
              options: const {1: '1 day', 3: '3', 7: '7'},
              selected: cubit.state.alertDays,
              onSelected: cubit.setAlertDays,
            ),
          ],
        ),
      ],
      privacy: const [
        'SkyCast never asks for your location. You choose the places.',
        'Places, trips and watches stay on this device.',
        'Forecasts are generated sample data, not live weather.',
      ],
    );
  }
}

class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    trailing: SegmentedButton<T>(
      showSelectedIcon: false,
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      segments: [
        for (final MapEntry(key: value, value: label) in options.entries)
          ButtonSegment(value: value, label: Text(label)),
      ],
      selected: {selected},
      onSelectionChanged: (v) => onSelected(v.first),
    ),
  );
}
