import 'package:propertypro/core/core.dart';

import '../cubits/prefs_cubit.dart';

class PropertySettings extends StatelessWidget {
  const PropertySettings({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'PropertyPro',
      sections: [
        SettingsSection(
          title: 'Use PropertyPro as',
          children: [
            RadioGroup<AppRole>(
              groupValue: prefs.role,
              onChanged: (r) {
                Navigator.of(context).popUntil((route) => route.isFirst);
                cubit.save(prefs.copyWith(role: r));
              },
              child: Column(
                children: [
                  for (final r in AppRole.values)
                    RadioListTile<AppRole>(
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
          title: 'Units',
          children: [
            SwitchListTile(
              title: const Text('Show sizes in square metres'),
              value: prefs.metric,
              onChanged: (v) => cubit.save(prefs.copyWith(metric: v)),
            ),
          ],
        ),
      ],
      privacy: const [
        'Your income, debts and savings never leave this device.',
        'Notes on saved homes are private to you.',
        'Agents see your name, offer terms and message when you make an offer.',
        'In demo mode nothing is sent to a real agency.',
      ],
    );
  }
}
