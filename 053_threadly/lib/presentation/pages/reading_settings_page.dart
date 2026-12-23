import 'package:threadly/core/core.dart';

import '../cubits/reading_cubit.dart';
import '../safety/safety_page.dart';
import '../widgets/note_menu.dart';
import 'muted_words_page.dart';

/// Core settings plus reading, writing and safety preferences.
class ReadingSettingsPage extends StatelessWidget {
  const ReadingSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ReadingCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'Threadly',
      privacy: const [
        'Notes, drafts and preferences are stored on this device by the '
            'built-in demo backend.',
        'Bookmarks, circles and muted words are visible only to you.',
        'Nobody is told when you mute, block or report them.',
        'The For you feed is ranked on the device from likes, reposts, replies '
            'and age. It uses no profile of you beyond who you follow.',
      ],
      sections: [
        SettingsSection(
          title: 'Reading',
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Note text size', style: context.text.bodyLarge),
                  const SizedBox(height: 8),
                  Text(
                    'The quick brown fox proofreads the lazy dog.',
                    style: context.text.bodyLarge?.copyWith(
                      fontSize: 16 * prefs.textScale,
                    ),
                  ),
                  Slider(
                    value: prefs.textScale,
                    min: 0.85,
                    max: 1.35,
                    divisions: 5,
                    label: Fmt.percent(prefs.textScale),
                    onChanged: cubit.setTextScale,
                  ),
                ],
              ),
            ),
            ListTile(
              title: const Text('Open on'),
              trailing: SegmentedButton<HomeFeed>(
                showSelectedIcon: false,
                segments: [
                  for (final feed in HomeFeed.values)
                    ButtonSegment(value: feed, label: Text(feed.label)),
                ],
                selected: {prefs.opensOn},
                onSelectionChanged: (s) => cubit.setOpensOn(s.first),
              ),
            ),
            SwitchListTile(
              title: const Text('Respect covered notes'),
              subtitle: const Text('Off shows spoilers right away'),
              value: prefs.coversWarnings,
              onChanged: (on) => cubit.setCoversWarnings(on: on),
            ),
          ],
        ),
        SettingsSection(
          title: 'Writing',
          children: [
            ListTile(
              title: const Text('Who can reply by default'),
              subtitle: Text(prefs.replyRule.label),
              onTap: () async {
                final rule = await pickReplyRule(context, prefs.replyRule);
                if (rule != null) cubit.setReplyRule(rule);
              },
            ),
          ],
        ),
        SettingsSection(
          title: 'Safety',
          children: [
            ListTile(
              title: const Text('Muted words'),
              subtitle: Text(
                prefs.mutedWords.isEmpty ? 'None' : prefs.mutedWords.join(', '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const MutedWordsPage()),
            ),
            ListTile(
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
