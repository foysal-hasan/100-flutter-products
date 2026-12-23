import 'package:calcify/core/core.dart';

import '../../domain/number_style.dart';
import '../cubits/palette_cubit.dart';
import '../cubits/settings_cubit.dart';

class CalcSettingsPage extends StatelessWidget {
  const CalcSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SettingsCubit>();
    final settings = cubit.state;
    final style = settings.style;
    return SettingsPage(
      appName: 'Calcify',
      sections: [
        const _PaletteSection(),
        SettingsSection(
          title: 'Results',
          children: [
            ListTile(
              title: const Text('Example'),
              trailing: Text(
                '${style.apply('1234567.891')}  ${style.apply('0.5')}',
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ),
            _Choice<int?>(
              title: 'Decimals',
              options: const {null: 'Auto', 2: '2', 4: '4', 6: '6'},
              selected: style.decimals,
              onSelected: (v) => cubit.save(
                settings.copyWith(
                  style: NumberStyle(decimals: v, isGrouped: style.isGrouped),
                ),
              ),
            ),
            SwitchListTile(
              title: const Text('Thousands separators'),
              value: style.isGrouped,
              onChanged: (v) => cubit.save(
                settings.copyWith(
                  style: NumberStyle(decimals: style.decimals, isGrouped: v),
                ),
              ),
            ),
            _Choice<bool>(
              title: 'Angles',
              options: const {true: 'Degrees', false: 'Radians'},
              selected: settings.degrees,
              onSelected: (v) => cubit.save(settings.copyWith(degrees: v)),
            ),
            _Choice<String>(
              title: 'Currency',
              options: const {r'$': r'$', '€': '€', '£': '£'},
              selected: settings.currency,
              onSelected: (v) => cubit.save(settings.copyWith(currency: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Behaviour',
          children: [
            _Choice<int>(
              title: 'Keep history',
              options: const {0: 'All', 30: '30 d', 90: '90 d'},
              selected: settings.keepDays,
              onSelected: (v) => cubit.save(settings.copyWith(keepDays: v)),
            ),
            SwitchListTile(
              title: const Text('Vibrate on key press'),
              value: settings.hasHaptics,
              onChanged: (v) => cubit.save(settings.copyWith(hasHaptics: v)),
            ),
          ],
        ),
      ],
      privacy: const [
        'Calculations, sheets and variables stay on this device.',
        'Calcify has no account, no ads and no tracking.',
        'Loan, savings and tax results are estimates, not financial advice.',
      ],
    );
  }
}

class _PaletteSection extends StatelessWidget {
  const _PaletteSection();

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<PaletteCubit>().state;
    return SettingsSection(
      title: 'Colour',
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final palette in Palette.values)
                Tooltip(
                  message: palette.label,
                  child: InkResponse(
                    onTap: () => context.read<PaletteCubit>().select(palette),
                    child: CircleAvatar(
                      backgroundColor: palette.color,
                      radius: 21,
                      child: palette == selected
                          ? const Icon(Icons.check_rounded, color: Colors.white)
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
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
