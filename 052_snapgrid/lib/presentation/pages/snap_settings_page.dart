import 'package:snapgrid/core/core.dart';

import '../cubits/snap_settings_cubit.dart';
import '../safety/safety_page.dart';
import 'people_page.dart';
import 'post_form_page.dart';

/// Core settings plus viewing, sharing and safety preferences.
class SnapSettingsPage extends StatelessWidget {
  const SnapSettingsPage({super.key});

  Future<void> _editWords(BuildContext context) async {
    final cubit = context.read<SnapSettingsCubit>();
    final words = await showDialog<String>(
      context: context,
      builder: (_) => _WordsDialog(cubit.state.hiddenWords),
    );
    if (words != null) cubit.setHiddenWords(words);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SnapSettingsCubit>();
    final settings = cubit.state;
    return SettingsPage(
      appName: 'SnapGrid',
      privacy: const [
        'Photos, comments and preferences are stored on this device by the '
            'built-in demo backend.',
        'Your camera and photo library are never opened.',
        'Close friends, mutes, blocks and reports are never announced.',
        'Albums are visible only to you.',
      ],
      sections: [
        SettingsSection(
          title: 'Viewing',
          children: [
            ListTile(
              title: const Text('Grid columns'),
              trailing: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 2, label: Text('2')),
                  ButtonSegment(value: 3, label: Text('3')),
                ],
                selected: {settings.gridColumns},
                onSelectionChanged: (s) => cubit.setGridColumns(s.first),
              ),
            ),
            SwitchListTile(
              title: const Text('Show like counts'),
              value: settings.showsLikeCounts,
              onChanged: (on) => cubit.setShowsLikeCounts(on: on),
            ),
          ],
        ),
        SettingsSection(
          title: 'Sharing',
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Text('Default audience', style: context.text.bodyLarge),
                  AudiencePicker(
                    value: settings.audience,
                    onChanged: cubit.setAudience,
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.stars_rounded),
              title: const Text('Close friends'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(
                const PeoplePage(kind: PeopleKind.closeFriends),
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Safety',
          children: [
            ListTile(
              leading: const Icon(Icons.filter_alt_outlined),
              title: const Text('Hidden words'),
              subtitle: Text(
                settings.hiddenWords.isEmpty
                    ? 'Comments are not filtered'
                    : settings.hiddenWords,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => _editWords(context),
            ),
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: const Text('Blocked, muted and reports'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const SafetyPage()),
            ),
          ],
        ),
      ],
    );
  }
}

class _WordsDialog extends StatefulWidget {
  const _WordsDialog(this.words);

  final String words;

  @override
  State<_WordsDialog> createState() => _WordsDialogState();
}

class _WordsDialogState extends State<_WordsDialog> {
  late final _words = TextEditingController(text: widget.words);

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Hidden words'),
    content: TextField(
      controller: _words,
      autofocus: true,
      minLines: 2,
      maxLines: 5,
      decoration: const InputDecoration(
        helperText: 'Separate words or phrases with commas',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => context.pop<void>(),
        child: const Text('Cancel'),
      ),
      TextButton(
        onPressed: () => context.pop(_words.text),
        child: const Text('Save'),
      ),
    ],
  );
}
