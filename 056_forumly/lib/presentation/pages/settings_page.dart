import 'package:forumly/core/core.dart';

import '../../domain/feed.dart';
import '../cubits/settings_cubit.dart';
import '../forum_scope.dart';
import 'restricted_page.dart';

class ForumSettingsPage extends StatelessWidget {
  const ForumSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SettingsCubit>();
    final settings = cubit.state;
    final restricted = context
        .watchForum()
        .members
        .where((m) => context.readForum().isQuiet(m.id))
        .length;
    return SettingsPage(
      appName: 'Forumly',
      sections: [
        SettingsSection(
          title: 'Reading',
          children: [
            _MenuTile<ThreadSort>(
              title: 'Default feed order',
              value: settings.defaultSort,
              values: ThreadSort.values,
              labelOf: (s) => s.label,
              onChanged: (s) => cubit.save(settings.copyWith(defaultSort: s)),
            ),
            _MenuTile<ReplySort>(
              title: 'Default reply order',
              value: settings.replySort,
              values: ReplySort.values,
              labelOf: (s) => s.label,
              onChanged: (s) => cubit.save(settings.copyWith(replySort: s)),
            ),
            SwitchListTile(
              title: const Text('Compact cards'),
              subtitle: const Text('Hide the preview text in feeds'),
              value: settings.compact,
              onChanged: (on) => cubit.save(settings.copyWith(compact: on)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Community',
          children: [
            SwitchListTile(
              title: const Text('New threads from people you follow'),
              subtitle: const Text('Show them in the inbox'),
              value: settings.inboxPosts,
              onChanged: (on) => cubit.save(settings.copyWith(inboxPosts: on)),
            ),
            SwitchListTile(
              title: const Text('Ask before leaving a community'),
              value: settings.confirmBeforeLeaving,
              onChanged: (on) =>
                  cubit.save(settings.copyWith(confirmBeforeLeaving: on)),
            ),
            ListTile(
              title: const Text('Muted and blocked'),
              trailing: Text('$restricted'),
              onTap: () => context.push<void>(const RestrictedPage()),
            ),
          ],
        ),
      ],
      privacy: const [
        'Threads and replies are public to everyone in Forumly.',
        'Drafts, saved threads, mutes and blocks are visible only to you.',
        'Moderators see who filed a report. The reported member does not.',
        'Reading preferences and recent searches stay on this device.',
      ],
    );
  }
}

class _MenuTile<T> extends StatelessWidget {
  const _MenuTile({
    required this.title,
    required this.value,
    required this.values,
    required this.labelOf,
    required this.onChanged,
  });

  final String title;
  final T value;
  final List<T> values;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    trailing: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        borderRadius: BorderRadius.circular(12),
        items: [
          for (final v in values)
            DropdownMenuItem(value: v, child: Text(labelOf(v))),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    ),
  );
}
