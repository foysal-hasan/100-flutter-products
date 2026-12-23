import 'package:metricly/core/core.dart';

import '../../domain/access.dart';
import '../../domain/period.dart';
import '../cubits/prefs_cubit.dart';
import 'customize_page.dart';

class BoardSettings extends StatelessWidget {
  const BoardSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'Metricly',
      sections: [
        SettingsSection(
          title: 'Your role',
          children: [
            RadioGroup<Role>(
              groupValue: prefs.role,
              onChanged: (r) => cubit.save(prefs.copyWith(role: r)),
              child: Column(
                children: [
                  for (final r in Role.values)
                    RadioListTile<Role>(
                      value: r,
                      title: Text(r.label),
                      subtitle: Text(r.summary),
                    ),
                ],
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Dashboard',
          children: [
            ListTile(
              title: const Text('Compare with'),
              trailing: DropdownButton<Compare>(
                value: prefs.compare,
                underline: const SizedBox(),
                items: [
                  for (final c in Compare.values)
                    DropdownMenuItem(value: c, child: Text(c.label)),
                ],
                onChanged: (c) => cubit.save(prefs.copyWith(compare: c)),
              ),
            ),
            SwitchListTile(
              title: const Text('Weeks start on Monday'),
              value: prefs.mondayFirst,
              onChanged: (v) => cubit.save(prefs.copyWith(mondayFirst: v)),
            ),
            ListTile(
              title: const Text('Key figures'),
              subtitle: Text(prefs.cards.map((m) => m.label).join(', ')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const CustomizePage()),
            ),
          ],
        ),
      ],
      privacy: const [
        'Metricly shows daily totals only. No visitor can be identified.',
        'Reports, goals, alerts and notes are shared with your workspace.',
        'Changes are recorded with your name in the audit trail.',
        'In demo mode all data stays on this device.',
      ],
    );
  }
}
