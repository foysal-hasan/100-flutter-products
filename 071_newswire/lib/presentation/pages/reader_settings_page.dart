import 'package:newswire/core/core.dart';

import '../../domain/alerts.dart';
import '../cubits/preferences_cubit.dart';
import '../reader_context.dart';
import '../widgets/reading_sheets.dart';
import 'keyword_alerts_page.dart';

class ReaderSettingsPage extends StatelessWidget {
  const ReaderSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const SettingsPage(
    appName: 'Newswire',
    sections: [_ReadingSection(), _AlertSection()],
    privacy: [
      'Your history, highlights and lists are visible only to you.',
      'Comments show your name to other readers.',
      'Recommendations use only the interests you choose, never your history.',
      'Clearing your history removes it for good.',
    ],
  );
}

class _ReadingSection extends StatelessWidget {
  const _ReadingSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PreferencesCubit>();
    return SettingsSection(
      title: 'Reading',
      children: [
        ListTile(
          title: const Text('Text style'),
          subtitle: Text(
            'Size ${prefs.textSize.round()}, '
            '${prefs.serifBody ? 'serif' : 'sans serif'}',
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.sheet<void>((_) => const TextStyleSheet()),
        ),
        SwitchListTile(
          title: const Text('Pictures in story lists'),
          value: prefs.showArtwork,
          onChanged: cubit.setShowArtwork,
        ),
        ListTile(
          title: const Text('Weekly goal'),
          subtitle: Text('${prefs.weeklyGoal} minutes'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Lower goal',
                onPressed: prefs.weeklyGoal <= 5
                    ? null
                    : () => cubit.setWeeklyGoal(prefs.weeklyGoal - 5),
                icon: const Icon(Icons.remove_rounded),
              ),
              IconButton(
                tooltip: 'Raise goal',
                onPressed: prefs.weeklyGoal >= 120
                    ? null
                    : () => cubit.setWeeklyGoal(prefs.weeklyGoal + 5),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
        ListTile(
          title: const Text('Stories per briefing'),
          trailing: SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 3, label: Text('3')),
              ButtonSegment(value: 5, label: Text('5')),
              ButtonSegment(value: 7, label: Text('7')),
            ],
            selected: {prefs.briefingSize},
            onSelectionChanged: (s) => cubit.setBriefingSize(s.first),
          ),
        ),
      ],
    );
  }
}

class _AlertSection extends StatelessWidget {
  const _AlertSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    return SettingsSection(
      title: 'Alerts inbox',
      children: [
        for (final kind in AlertKind.values)
          SwitchListTile(
            title: Text(kind.label),
            value: prefs.alerts.contains(kind),
            onChanged: (_) =>
                context.read<PreferencesCubit>().toggleAlert(kind),
          ),
        ListTile(
          title: const Text('Manage keywords'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push<void>(const KeywordAlertsPage()),
        ),
      ],
    );
  }
}
