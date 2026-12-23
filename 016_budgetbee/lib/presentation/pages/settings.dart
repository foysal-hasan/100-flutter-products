import 'package:budgetbee/core/core.dart';

import '../cubits/prefs_cubit.dart';
import 'income_page.dart';
import 'manage_envelopes_page.dart';

/// Core settings with BudgetBee's own preferences.
class BudgetSettingsPage extends StatelessWidget {
  const BudgetSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'BudgetBee',
      sections: [
        SettingsSection(
          title: 'Budget',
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
            SwitchListTile(
              value: prefs.hideCents,
              onChanged: (v) => cubit.save(prefs.copyWith(hideCents: v)),
              title: const Text('Round summaries'),
              subtitle: const Text('Hide cents on cards and charts'),
            ),
            ListTile(
              title: const Text('Envelopes'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const ManageEnvelopesPage()),
            ),
            ListTile(
              title: const Text('Income'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const IncomePage()),
            ),
          ],
        ),
        SettingsSection(
          title: 'Alerts',
          children: [
            ListTile(
              title: const Text('Running low at'),
              trailing: DropdownButton<double>(
                value: prefs.lowAt,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 0.7, child: Text('70% used')),
                  DropdownMenuItem(value: 0.8, child: Text('80% used')),
                  DropdownMenuItem(value: 0.9, child: Text('90% used')),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(lowAt: v)),
              ),
            ),
            ListTile(
              title: const Text('Bill reminders'),
              trailing: DropdownButton<int>(
                value: prefs.dueSoonDays,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1 day before')),
                  DropdownMenuItem(value: 3, child: Text('3 days before')),
                  DropdownMenuItem(value: 7, child: Text('7 days before')),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(dueSoonDays: v)),
              ),
            ),
          ],
        ),
      ],
      privacy: const [
        'Your budget is stored on this device while the app runs with its built-in demo server.',
        'BudgetBee never connects to a bank. You enter every amount yourself.',
        'Copying a CSV or data export puts it on your clipboard, where other apps may read it.',
      ],
    );
  }
}
