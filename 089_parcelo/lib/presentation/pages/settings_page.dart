import 'package:parcelo/core/core.dart';

import '../cubits/prefs_cubit.dart';

class ProductSettingsPage extends StatelessWidget {
  const ProductSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrefsCubit>();
    final prefs = context.prefs;
    return SettingsPage(
      appName: 'Parcelo',
      privacy: const [
        'Tracking codes and addresses are used only to follow your parcels.',
        'The clipboard is read only when you tap Paste.',
        'Maps are drawings. Your location is never requested.',
        'Claims are shared with the carrier you send them to.',
      ],
      sections: [
        SettingsSection(
          title: 'Parcels',
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Text(
                    'Archive finished parcels after',
                    style: context.text.bodyLarge,
                  ),
                  ChoiceChips<int?>(
                    values: const [3, 7, 14, 30, null],
                    selected: prefs.autoArchiveDays,
                    labelOf: (days) => days == null ? 'Never' : '$days days',
                    onSelected: (days) =>
                        cubit.save(prefs.copyWith(autoArchiveDays: () => days)),
                  ),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Only important updates'),
              subtitle: const Text('Hides routine scans from the inbox'),
              value: prefs.onlyImportant,
              onChanged: (v) => cubit.save(prefs.copyWith(onlyImportant: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Region',
          children: [
            SwitchListTile(
              title: const Text('Week starts on Sunday'),
              value: prefs.weekStartsSunday,
              onChanged: (v) => cubit.save(prefs.copyWith(weekStartsSunday: v)),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Text('Currency', style: context.text.bodyLarge),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ChoiceChips<String>(
                      values: const [r'$', '€', '£', '¥'],
                      selected: prefs.symbol,
                      onSelected: (symbol) =>
                          cubit.save(prefs.copyWith(symbol: symbol)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
