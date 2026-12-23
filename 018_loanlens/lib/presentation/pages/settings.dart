import 'package:loanlens/core/core.dart';

import '../cubits/prefs_cubit.dart';

class LensSettingsPage extends StatelessWidget {
  const LensSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'LoanLens',
      sections: [
        SettingsSection(
          title: 'Money',
          children: [
            ListTile(
              title: const Text('Currency'),
              trailing: DropdownButton<String>(
                value: prefs.symbol,
                underline: const SizedBox.shrink(),
                items: [
                  for (final s in Prefs.symbols)
                    DropdownMenuItem(value: s, child: Text(s)),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(symbol: v)),
              ),
            ),
            ListTile(
              title: const Text('Income for loans'),
              subtitle: const Text('Used by "What can I afford?"'),
              trailing: DropdownButton<double>(
                value: prefs.debtShare,
                underline: const SizedBox.shrink(),
                items: [
                  for (final MapEntry(:key, :value) in Prefs.shares.entries)
                    DropdownMenuItem(value: key, child: Text(value)),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(debtShare: v)),
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'My loans',
          children: [
            ListTile(
              title: const Text('Show under Pay next'),
              trailing: DropdownButton<int>(
                value: prefs.dueSoonDays,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 3, child: Text('3 days before')),
                  DropdownMenuItem(value: 7, child: Text('7 days before')),
                  DropdownMenuItem(value: 14, child: Text('14 days before')),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(dueSoonDays: v)),
              ),
            ),
          ],
        ),
      ],
      privacy: const [
        'Your loans stay on this device while the app runs with its built-in demo server.',
        'LoanLens is not connected to a bank and never moves money. You record every payment.',
        'All figures are estimates, not financial advice. Your contract decides.',
      ],
    );
  }
}
