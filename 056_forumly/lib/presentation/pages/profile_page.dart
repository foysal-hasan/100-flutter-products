import 'package:forumly/core/core.dart';

import '../../domain/forum.dart';
import '../../domain/karma.dart';
import '../../domain/moderation.dart';
import '../../domain/people.dart';
import '../forum_scope.dart';
import '../widgets/activity_list.dart';
import '../widgets/rank_card.dart';
import 'drafts_page.dart';
import 'karma_page.dart';
import 'moderation_page.dart';
import 'settings_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user);
    if (user == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(
        title: const Text('You'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const ForumSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<ForumThread>(
        builder: (context, _) {
          final forum = context.watchForum();
          final drafts = context.watch<CollectionCubit<Draft>>().items.length;
          final karma = karmaReport(
            userId: user.id,
            viewerId: user.id,
            threads: forum.threads,
            replies: forum.replies,
            now: DateTime.now(),
          );
          final queue = moderationQueue(
            forum.reports,
            forum.communities,
            user.id,
          ).length;
          final following = forum.bonds
              .where((b) => b.kind == BondKind.follow)
              .length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              Row(
                children: [
                  Avatar(user.name, size: 68),
                  const SizedBox(width: Gap.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.headlineSmall,
                        ),
                        Text(
                          '@${handleFor(user.name)} · Following $following',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.lg),
              RankCard(
                report: karma,
                onTap: () => context.push<void>(const KarmaPage()),
              ),
              const SizedBox(height: Gap.md),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit_note_rounded),
                      title: const Text('Drafts'),
                      trailing: Text('$drafts'),
                      onTap: () => context.push<void>(const DraftsPage()),
                    ),
                    if (forum.moderatesAny) ...[
                      const Divider(indent: 16),
                      ListTile(
                        leading: const Icon(Icons.gavel_rounded),
                        title: const Text('Moderation'),
                        trailing: queue == 0
                            ? const Text('All clear')
                            : Badge.count(count: queue),
                        onTap: () => context.push<void>(const ModerationPage()),
                      ),
                    ],
                  ],
                ),
              ),
              ActivityList(userId: user.id, forum: forum),
            ],
          );
        },
      ),
    );
  }
}
