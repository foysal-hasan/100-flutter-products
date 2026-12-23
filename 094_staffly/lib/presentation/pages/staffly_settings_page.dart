import 'package:staffly/core/core.dart';

import '../../domain/access.dart';
import '../cubits/people_desk.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import 'audit_page.dart';
import 'holidays_page.dart';
import 'news_page.dart';
import 'onboarding_page.dart';

class StafflySettingsPage extends StatelessWidget {
  const StafflySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PreferencesCubit>();
    final p = cubit.state;
    return SettingsPage(
      appName: 'Staffly',
      privacy: const [
        'Employee records are stored on this device while the demo backend is active.',
        'Phone numbers, balances, documents and timesheets are visible to the person, their managers and HR only.',
        'Birthdays are shown without the year.',
        'The time clock records the time and whether you work remotely, never your location.',
      ],
      sections: [
        SettingsSection(
          title: 'Work',
          children: [
            ChoiceSetting<Role>(
              icon: Icons.badge_outlined,
              title: 'Working as',
              values: Role.values,
              selected: p.role,
              labelOf: (r) => r.label,
              detailOf: (r) => r.description,
              onSelected: (r) => cubit.set(p.copyWith(role: r)),
            ),
            ChoiceSetting<int>(
              icon: Icons.free_breakfast_outlined,
              title: 'Usual break',
              values: const [0, 15, 30, 45, 60],
              selected: p.usualBreak,
              labelOf: (m) => m == 0 ? 'None' : '$m minutes',
              onSelected: (m) => cubit.set(p.copyWith(usualBreak: m)),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.home_work_outlined),
              title: const Text('I usually work remotely'),
              value: p.startRemote,
              onChanged: (v) => cubit.set(p.copyWith(startRemote: v)),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.cake_outlined),
              title: const Text('Show birthdays and anniversaries'),
              value: p.showCelebrations,
              onChanged: (v) => cubit.set(p.copyWith(showCelebrations: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Company',
          children: [
            const LinkSetting(
              icon: Icons.campaign_outlined,
              title: 'News',
              page: NewsPage(),
            ),
            const LinkSetting(
              icon: Icons.checklist_rounded,
              title: 'Onboarding',
              page: OnboardingListPage(),
            ),
            const LinkSetting(
              icon: Icons.celebration_outlined,
              title: 'Public holidays',
              page: HolidaysPage(),
            ),
            if (context.access.canManage)
              const LinkSetting(
                icon: Icons.history_rounded,
                title: 'Audit trail',
                page: AuditPage(),
              ),
          ],
        ),
      ],
    );
  }
}
