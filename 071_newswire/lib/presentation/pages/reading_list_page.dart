import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/library.dart';
import '../reader_context.dart';
import '../widgets/article_widgets.dart';
import '../widgets/reading_list_sheets.dart';

class ReadingListPage extends StatelessWidget {
  const ReadingListPage({super.key, required this.listId});

  final String listId;

  @override
  Widget build(BuildContext context) {
    final list = context.watch<CollectionCubit<ReadingList>>().byId(listId);
    if (list == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.folder_off_outlined,
          title: 'This list was deleted',
        ),
      );
    }
    final articles = {for (final a in context.all<Article>()) a.id: a};
    final stories = [for (final id in list.articleIds) ?articles[id]];
    final log = context.readingLog;
    final read = stories.where((a) => log.isRead(a.id)).length;
    final minutes = stories
        .where((a) => !log.isRead(a.id))
        .fold<int>(0, (sum, a) => sum + a.readingMinutes);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Rename list',
            onPressed: () =>
                context.sheet<void>((_) => ReadingListSheet(existing: list)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete list',
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(list, '"${list.name}" deleted'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(list.name, style: context.text.headlineLarge),
          const SizedBox(height: Gap.xs),
          Text(
            'Created ${Fmt.date(list.createdAt)}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (stories.isEmpty)
            const EmptyState(
              icon: Icons.playlist_add_rounded,
              title: 'An empty list',
              message: 'Open a story and choose "Add to list".',
            )
          else ...[
            const SizedBox(height: Gap.lg),
            LinearProgressIndicator(
              value: read / stories.length,
              minHeight: 6,
              backgroundColor: context.colors.outlineVariant,
            ),
            const SizedBox(height: Gap.sm),
            Text(
              read == stories.length
                  ? 'All ${stories.length} read'
                  : '$read of ${stories.length} read · $minutes min left',
              style: context.text.labelLarge,
            ),
            for (final story in stories)
              ArticleRow(
                story,
                trailing: IconButton(
                  tooltip: 'Remove from list',
                  onPressed: () => context.store<ReadingList>().update(
                    list.toggle(story.id),
                  ),
                  icon: const Icon(Icons.playlist_remove_rounded),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
