import 'package:unitly/core/core.dart';

import '../../domain/units.dart';
import '../cubits/settings_cubit.dart';
import 'custom_units_page.dart';

class UnitSettingsPage extends StatelessWidget {
  const UnitSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SettingsCubit>();
    final settings = cubit.state;
    return SettingsPage(
      appName: 'Unitly',
      sections: [
        SettingsSection(
          title: 'Results',
          children: [
            ListTile(
              title: const Text('Example'),
              trailing: Text(
                '26.2 mi = ${settings.format(42164.8128)} m',
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ),
            _Choice<int>(
              title: 'Precision',
              options: const {4: '4', 6: '6', 8: '8 digits'},
              selected: settings.digits,
              onSelected: (v) => cubit.save(settings.copyWith(digits: v)),
            ),
            SwitchListTile(
              title: const Text('Thousands separators'),
              value: settings.isGrouped,
              onChanged: (v) => cubit.save(settings.copyWith(isGrouped: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Units',
          children: [
            _Choice<UnitSystem>(
              title: 'Show first',
              options: const {
                UnitSystem.metric: 'Metric',
                UnitSystem.imperial: 'US and UK',
              },
              selected: settings.prefers,
              onSelected: (v) => cubit.save(settings.copyWith(prefers: v)),
            ),
            ListTile(
              title: const Text('My own units'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const CustomUnitsPage()),
            ),
          ],
        ),
        SettingsSection(
          title: 'History',
          children: [
            SwitchListTile(
              title: const Text('Save automatically'),
              subtitle: const Text('Keeps a conversion when you leave it'),
              value: settings.savesAutomatically,
              onChanged: (v) =>
                  cubit.save(settings.copyWith(savesAutomatically: v)),
            ),
          ],
        ),
      ],
      privacy: const [
        'Unitly works offline. Nothing you convert leaves this device.',
        'There is no account, no advertising and no tracking.',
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
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)),
      ),
      segments: [
        for (final MapEntry(key: value, value: label) in options.entries)
          ButtonSegment(value: value, label: Text(label)),
      ],
      selected: {selected},
      onSelectionChanged: (v) => onSelected(v.first),
    ),
  );
}
