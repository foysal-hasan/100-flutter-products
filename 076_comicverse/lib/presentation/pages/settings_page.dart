import 'package:comicverse/core/core.dart';

import '../../domain/longbox.dart';
import '../cubits/reader_prefs.dart';

class ReaderSettingsPage extends StatelessWidget {
  const ReaderSettingsPage({super.key});

  static const _budgets = [0, 2000, 3000, 5000, 7500, 10000];

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ReaderPrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'ComicVerse',
      privacy: const [
        'Your longbox, reading log and lists belong to your account and are '
            'never shared with shops or publishers.',
        'Guide values are estimates calculated on your device, not offers to '
            'buy.',
        'Export or delete everything at any time from Settings.',
      ],
      sections: [
        SettingsSection(
          title: 'Reading',
          children: [
            SwitchListTile(
              title: const Text('Read right to left'),
              subtitle: const Text('Turns pages in manga order'),
              value: prefs.rightToLeft,
              onChanged: (v) => cubit.save(prefs.copyWith(rightToLeft: v)),
            ),
            SwitchListTile(
              title: const Text('Hide spoilers'),
              subtitle: const Text(
                'Keeps the reason an issue is a key hidden until you read it',
              ),
              value: prefs.hideSpoilers,
              onChanged: (v) => cubit.save(prefs.copyWith(hideSpoilers: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Collecting',
          children: [
            ListTile(
              title: const Text('Monthly pull budget'),
              trailing: DropdownButton<int>(
                value: prefs.budgetCents,
                underline: const SizedBox.shrink(),
                items: [
                  for (final cents in _budgets)
                    DropdownMenuItem(
                      value: cents,
                      child: Text(
                        cents == 0
                            ? 'None'
                            : Fmt.money(cents / 100, decimals: 0),
                      ),
                    ),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(budgetCents: v)),
              ),
            ),
            ListTile(
              title: const Text('Grade for new copies'),
              trailing: DropdownButton<Grade>(
                value: prefs.defaultGrade,
                underline: const SizedBox.shrink(),
                items: [
                  for (final grade in Grade.values)
                    DropdownMenuItem(value: grade, child: Text(grade.label)),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(defaultGrade: v)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
