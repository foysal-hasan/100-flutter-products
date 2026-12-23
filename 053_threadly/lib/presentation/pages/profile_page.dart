import 'package:threadly/core/core.dart';

import '../../domain/timeline.dart';
import '../../domain/writer.dart';
import '../widgets/lookups.dart';
import '../widgets/note_tile.dart';
import '../widgets/notes_view.dart';
import '../widgets/profile_top.dart';
import 'habit_page.dart';
import 'people_page.dart';
import 'profile_form_page.dart';
import 'reading_settings_page.dart';

enum _Section {
  notes('Notes'),
  replies('Replies'),
  reposts('Reposts'),
  likes('Likes');

  const _Section(this.label);

  final String label;
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  var _section = _Section.notes;

  @override
  Widget build(BuildContext context) {
    final writers = context.watch<WritersCubit>();
    final profile = writers.byId(me);
    final name = context.select((AccountCubit c) => c.state.user?.name ?? '');
    final rules = context.watchRules();
    final followers =
        (profile?.followers ?? 0) +
        writers.items.where((w) => w.followsMeSince != null).length;
    final following = writers.items.where((w) => w.isFollowed).length;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const ReadingSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: NotesView(
        builder: (context, notes) {
          final shown =
              notes
                  .where(
                    (n) =>
                        rules.canSee(n) &&
                        switch (_section) {
                          _Section.notes => n.isMine && n.parentId == null,
                          _Section.replies => n.isMine && n.parentId != null,
                          _Section.reposts => n.isReposted,
                          _Section.likes => n.isLiked,
                        },
                  )
                  .toList()
                ..sort((a, b) {
                  if (_section == _Section.notes && a.isPinned != b.isPinned) {
                    return a.isPinned ? -1 : 1;
                  }
                  return b.postedAt.compareTo(a.postedAt);
                });
          final counts = replyCounts(notes);
          return ListView(
            children: [
              if (profile != null)
                ProfileTop(
                  writer: profile,
                  name: name,
                  stats: [
                    (
                      '${Fmt.compact(followers)} followers',
                      () => context.push<void>(
                        const PeoplePage(showsFollowers: true),
                      ),
                    ),
                    (
                      '$following following',
                      () => context.push<void>(
                        const PeoplePage(showsFollowers: false),
                      ),
                    ),
                  ],
                  actions: [
                    OutlinedButton(
                      onPressed: () =>
                          context.push<void>(ProfileFormPage(profile: profile)),
                      child: const Text('Edit profile'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.push<void>(const HabitPage()),
                      child: const Text('Writing habit'),
                    ),
                  ],
                ),
              ChoiceChips<_Section>(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                values: _Section.values,
                selected: _section,
                labelOf: (s) => s.label,
                onSelected: (s) => setState(() => _section = s),
              ),
              const Divider(),
              if (shown.isEmpty)
                EmptyState(
                  icon: Icons.notes_rounded,
                  title: switch (_section) {
                    _Section.notes => 'You have not written anything yet',
                    _Section.replies => 'No replies yet',
                    _Section.reposts => 'Nothing reposted',
                    _Section.likes => 'Nothing liked',
                  },
                ),
              for (final note in shown)
                NoteTile(
                  note: note,
                  label: note.isPinned && _section == _Section.notes
                      ? 'Pinned'
                      : null,
                  replyCount: counts[note.id] ?? 0,
                ),
            ],
          );
        },
      ),
    );
  }
}
