import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../cubits/prefs_cubit.dart';

class ProductSettingsPage extends StatelessWidget {
  const ProductSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrefsCubit>();
    final prefs = context.prefs;
    return SettingsPage(
      appName: 'ScanVault',
      privacy: const [
        'The demo camera shows drawn sample sheets. The real camera and photo '
            'library are never opened.',
        'Text is read on the device. Nothing is sent to a recognition service.',
        'The vault PIN hides documents inside the app. It does not encrypt '
            'them.',
        'Copied text goes to your clipboard only when you ask for it.',
      ],
      sections: [
        SettingsSection(
          title: 'Scanning',
          children: [
            _Choice<PageFilter>(
              title: 'Look of new pages',
              values: PageFilter.values,
              selected: prefs.defaultFilter,
              labelOf: (filter) => filter.label,
              onSelected: (v) => cubit.save(prefs.copyWith(defaultFilter: v)),
            ),
            SwitchListTile(
              title: const Text('Read details from the text'),
              subtitle: const Text('Title, kind, amount, dates and tags'),
              value: prefs.suggestDetails,
              onChanged: (v) => cubit.save(prefs.copyWith(suggestDetails: v)),
            ),
            _Choice<String>(
              title: 'Currency',
              values: const [r'$', '€', '£', '¥'],
              selected: prefs.symbol,
              labelOf: (symbol) => symbol,
              onSelected: (v) => cubit.save(prefs.copyWith(symbol: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Safety and reminders',
          children: [
            _Choice<int>(
              title: 'Remind me before papers expire',
              values: const [7, 14, 30, 60],
              selected: prefs.warnDays,
              labelOf: (days) => '$days days',
              onSelected: (v) => cubit.save(prefs.copyWith(warnDays: v)),
            ),
            _Choice<int>(
              title: 'Keep deleted papers for',
              values: const [7, 30, 90],
              selected: prefs.retentionDays,
              labelOf: (days) => '$days days',
              onSelected: (v) => cubit.save(prefs.copyWith(retentionDays: v)),
            ),
            _Choice<int>(
              title: 'Lock the vault after',
              values: const [1, 5, 15],
              selected: prefs.lockMinutes,
              labelOf: (minutes) => '$minutes min',
              onSelected: (v) => cubit.save(prefs.copyWith(lockMinutes: v)),
            ),
          ],
        ),
      ],
    );
  }
}

class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
    child: SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Text(title, style: context.text.bodyLarge),
          ChoiceChips<T>(
            values: values,
            selected: selected,
            labelOf: labelOf,
            onSelected: onSelected,
          ),
        ],
      ),
    ),
  );
}
