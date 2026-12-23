import 'package:recordbox/core/core.dart';

import '../cubits/crate_prefs.dart';

class CrateSettingsPage extends StatelessWidget {
  const CrateSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CratePrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'RecordBox',
      privacy: const [
        'Your crate, loans and sales are private to your account.',
        'Borrower names stay with your data and are never contacted.',
        'Values are estimates from the prices and grades you enter, not offers.',
      ],
      sections: [
        SettingsSection(
          title: 'Crate',
          children: [
            _Choice<String>(
              title: 'Currency sign',
              value: prefs.symbol,
              options: const {r'$': r'$', '€': '€', '£': '£', '¥': '¥'},
              onChanged: (v) => cubit.save(prefs.copyWith(symbol: v)),
            ),
            SwitchListTile(
              title: const Text('Show values in the crate'),
              value: prefs.showValues,
              onChanged: (v) => cubit.save(prefs.copyWith(showValues: v)),
            ),
            SwitchListTile(
              title: const Text('Covers in a grid'),
              value: prefs.isGrid,
              onChanged: (v) => cubit.save(prefs.copyWith(isGrid: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Care and loans',
          children: [
            _Choice<int>(
              title: 'Clean after',
              value: prefs.cleanEvery,
              options: const {
                5: '5 spins',
                8: '8 spins',
                12: '12 spins',
                20: '20 spins',
              },
              onChanged: (v) => cubit.save(prefs.copyWith(cleanEvery: v)),
            ),
            _Choice<int>(
              title: 'Usual loan',
              value: prefs.loanDays,
              options: const {7: '1 week', 14: '2 weeks', 30: '30 days'},
              onChanged: (v) => cubit.save(prefs.copyWith(loanDays: v)),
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
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String title;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    trailing: DropdownButton<T>(
      value: value,
      underline: const SizedBox.shrink(),
      items: [
        for (final MapEntry(key: option, value: label) in options.entries)
          DropdownMenuItem(value: option, child: Text(label)),
      ],
      onChanged: onChanged,
    ),
  );
}
