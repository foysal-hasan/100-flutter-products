import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/costs.dart';
import '../cubits/prefs_cubit.dart';
import 'audit_page.dart';

class FleetSettings extends StatelessWidget {
  const FleetSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    final isManager = prefs.role == Role.manager;
    return SettingsPage(
      appName: 'FleetView',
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
          title: isManager ? 'Company rules' : 'Company rules (manager only)',
          children: [
            ListTile(
              title: const Text('Approve orders above'),
              trailing: DropdownButton<int>(
                value: prefs.approvalCents,
                underline: const SizedBox(),
                items: [
                  for (final c in const [25000, 50000, 100000, 250000])
                    DropdownMenuItem(value: c, child: Text(money(c))),
                ],
                onChanged: isManager
                    ? (c) => cubit.save(prefs.copyWith(approvalCents: c))
                    : null,
              ),
            ),
            ListTile(
              title: const Text('Driving hours a day'),
              trailing: DropdownButton<int>(
                value: prefs.maxDrivingHours,
                underline: const SizedBox(),
                items: [
                  for (final h in const [6, 8, 9, 10])
                    DropdownMenuItem(value: h, child: Text('$h hours')),
                ],
                onChanged: isManager
                    ? (h) => cubit.save(prefs.copyWith(maxDrivingHours: h))
                    : null,
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Display',
          children: [
            SwitchListTile(
              title: const Text('Distances in miles'),
              value: prefs.miles,
              onChanged: (v) => cubit.save(prefs.copyWith(miles: v)),
            ),
            ListTile(
              title: const Text('Audit trail'),
              subtitle: const Text('Who changed what, and when'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const AuditPage()),
            ),
          ],
        ),
      ],
      privacy: const [
        'Vehicle positions are calculated from planned trips. No GPS is used.',
        'Safety events are visible to everyone who can open a driver.',
        'Every change is recorded with your name in the audit trail.',
        'In demo mode all data stays on this device.',
      ],
    );
  }
}
