import 'package:forumly/core/core.dart';

import '../../domain/feed.dart';
import '../../domain/forum.dart';
import '../forum_scope.dart';
import '../widgets/thread_card.dart';

class SavedPage extends StatefulWidget {
  const SavedPage({super.key});

  @override
  State<SavedPage> createState() => _SavedPageState();
}

class _SavedPageState extends State<SavedPage> {
  String? _communityId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Saved')),
    body: CollectionView<ForumThread>(
      builder: (context, _) {
        final forum = context.watchForum();
        final saved = sortThreads(
          forum.savedThreads,
          ThreadSort.latest,
          DateTime.now(),
        );
        if (saved.isEmpty) {
          return EmptyState(
            icon: Icons.bookmark_border_rounded,
            title: 'Nothing saved yet',
            message: 'Tap the bookmark on a thread to keep it here.',
            actionLabel: 'Browse the feed',
            onAction: () => AppShell.goTo(context, 0),
          );
        }
        final communities = {for (final t in saved) t.communityId}.toList();
        final filter = communities.contains(_communityId) ? _communityId : null;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            ChoiceChips<String?>(
              values: [null, ...communities],
              selected: filter,
              labelOf: (id) => id == null
                  ? 'All (${saved.length})'
                  : forum.community(id)?.name ?? 'Other',
              onSelected: (id) => setState(() => _communityId = id),
            ),
            const SizedBox(height: Gap.md),
            for (final t in saved)
              if (filter == null || t.communityId == filter)
                ThreadCard(key: ValueKey(t.id), thread: t, forum: forum),
          ],
        );
      },
    ),
  );
}
