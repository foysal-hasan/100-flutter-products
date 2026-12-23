import 'package:hirely/core/core.dart';

import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import 'documents_page.dart';
import 'saved_page.dart';

class HirelySettingsPage extends StatelessWidget {
  const HirelySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PreferencesCubit>();
    final p = cubit.state;
    return SettingsPage(
      appName: 'Hirely',
      privacy: const [
        'Your profile, documents and applications are stored on this device while the demo backend is active.',
        'Match scores are calculated on the device from your skills, salary goal, city and experience.',
        'Private notes are never part of an application.',
        'Reviews are published without your name.',
      ],
      sections: [
        SettingsSection(
          title: 'Job search',
          children: [
            ChoiceSetting<SalaryPeriod>(
              icon: Icons.payments_outlined,
              title: 'Show salaries',
              values: SalaryPeriod.values,
              selected: p.period,
              labelOf: (s) => s.label,
              onSelected: (s) => cubit.set(p.copyWith(period: s)),
            ),
            ChoiceSetting<Currency>(
              icon: Icons.currency_exchange_rounded,
              title: 'Currency',
              values: Currency.values,
              selected: p.currency,
              labelOf: (c) => '${c.label} (${c.symbol})',
              onSelected: (c) => cubit.set(p.copyWith(currency: c)),
            ),
            ChoiceSetting<int>(
              icon: Icons.notifications_active_outlined,
              title: 'Remind me to follow up',
              values: const [5, 7, 10, 14],
              selected: p.followUpDays,
              labelOf: (d) => 'After $d days without news',
              onSelected: (d) => cubit.set(p.copyWith(followUpDays: d)),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.bolt_rounded),
              title: const Text('Show match scores'),
              value: p.showMatch,
              onChanged: (v) => cubit.set(p.copyWith(showMatch: v)),
            ),
          ],
        ),
        const SettingsSection(
          title: 'Your things',
          children: [
            LinkSetting(
              icon: Icons.folder_open_rounded,
              title: 'CVs and cover letters',
              page: DocumentsPage(),
            ),
            LinkSetting(
              icon: Icons.bookmarks_outlined,
              title: 'Saved jobs and searches',
              page: SavedPage(),
            ),
          ],
        ),
      ],
    );
  }
}
