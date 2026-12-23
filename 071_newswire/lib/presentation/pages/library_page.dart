import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/briefing.dart';
import '../../domain/library.dart';
import '../reader_context.dart';
import '../widgets/article_widgets.dart';
import '../widgets/reading_list_sheets.dart';
import 'highlights_page.dart';
import 'reading_list_page.dart';

/// Saved stories, reading lists and highlights.
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  /// Minutes available, or null to show everything.
  int? _minutes;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Library'),
      actions: [
        IconButton(
          tooltip: 'Highlights',
          onPressed: () => context.push<void>(const HighlightsPage()),
          icon: const Icon(Icons.border_color_rounded),
        ),
        IconButton(
          tooltip: 'New reading list',
          onPressed: () => context.sheet<void>((_) => const ReadingListSheet()),
          icon: const Icon(Icons.create_new_folder_outlined),
        ),
      ],
    ),
    body: CollectionView<Article>(
      builder: (context, items) {
        final log = context.readingLog;
        final saved = edition(items).where((a) => a.isSaved).toList();
        final minutes = _minutes;
        final shown = minutes == null
            ? saved
            : fitInto(minutes, saved.where((a) => !log.isRead(a.id)).toList());
        final total = shown.fold<int>(0, (sum, a) => sum + a.readingMinutes);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            const _Lists(),
            const RuledHeader('Saved for later'),
            if (saved.isEmpty)
              EmptyState(
                icon: Icons.bookmark_outline_rounded,
                title: 'Nothing saved',
                message: 'Bookmark a story to read it later.',
                actionLabel: 'Browse stories',
                onAction: () => AppShell.goTo(context, 0),
              )
            else ...[
              ChoiceChips<int?>(
                values: const [null, 3, 5, 10],
                selected: _minutes,
                labelOf: (m) => m == null ? 'All' : 'I have $m min',
                onSelected: (m) => setState(() => _minutes = m),
              ),
              const SizedBox(height: Gap.sm),
              if (shown.isEmpty)
                EmptyState(
                  icon: Icons.timer_outlined,
                  title: 'Nothing unread fits',
                  message: 'Try a longer break or show everything you saved.',
                  actionLabel: 'Show all',
                  onAction: () => setState(() => _minutes = null),
                )
              else ...[
                Text(
                  '${shown.length} ${shown.length == 1 ? 'story' : 'stories'} '
                  '· $total min of reading',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                for (final article in shown) ArticleRow(article),
              ],
            ],
          ],
        );
      },
    ),
  );
}

class _Lists extends StatelessWidget {
  const _Lists();

  @override
  Widget build(BuildContext context) {
    final lists = context.all<ReadingList>();
    final articles = {for (final a in context.all<Article>()) a.id: a};
    if (lists.isEmpty) {
      return AppCard(
        onTap: () => context.sheet<void>((_) => const ReadingListSheet()),
        child: const Row(
          spacing: Gap.md,
          children: [
            Icon(Icons.create_new_folder_outlined),
            Expanded(child: Text('Group stories into your first reading list')),
          ],
        ),
      );
    }
    return SizedBox(
      height: 172,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: lists.length,
        separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
        itemBuilder: (context, i) {
          final list = lists[i];
          final covers = [
            for (final id in list.articleIds.take(2)) ?articles[id],
          ];
          return SizedBox(
            width: 168,
            child: AppCard(
              padding: EdgeInsets.zero,
              onTap: () => context.push<void>(ReadingListPage(listId: list.id)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: covers.isEmpty
                        ? ColoredBox(
                            color: context.colors.outlineVariant,
                            child: const Center(
                              child: Icon(Icons.article_outlined),
                            ),
                          )
                        : Row(
                            spacing: 2,
                            children: [
                              for (final cover in covers)
                                Expanded(child: ArticleArt(cover)),
                            ],
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          list.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall,
                        ),
                        Text(
                          '${list.articleIds.length} saved',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
