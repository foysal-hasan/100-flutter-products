import 'package:wordsmith/core/core.dart';

import '../../domain/review.dart';
import '../../domain/word.dart';
import '../../domain/word_book.dart';
import '../book_context.dart';
import 'list_form_sheet.dart';
import 'list_page.dart';
import 'notebook_page.dart';

class ListsPage extends StatelessWidget {
  const ListsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your lists'),
        actions: [
          IconButton(
            tooltip: 'New list',
            onPressed: () => ListFormSheet.show(context),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: CollectionView<WordList>(
        builder: (context, lists) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            AppCard(
              color: context.colors.tertiary.withValues(alpha: 0.12),
              onTap: () => context.push<void>(const NotebookPage()),
              child: Row(
                children: [
                  Icon(
                    Icons.edit_note_rounded,
                    size: 30,
                    color: context.colors.onSurface,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Notebook', style: context.text.titleLarge),
                        Text(
                          '${book.sentences.length} sentences you wrote',
                          style: context.text.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (lists.isEmpty)
              EmptyState(
                icon: Icons.bookmarks_outlined,
                title: 'No lists yet',
                message: 'Collect words for an essay, a trip or an exam.',
                actionLabel: 'New list',
                onAction: () => ListFormSheet.show(context),
              ),
            for (final l in lists) _ListCard(list: l, book: book),
          ],
        ),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.list, required this.book});

  final WordList list;
  final WordBook book;

  @override
  Widget build(BuildContext context) {
    final words = list.wordIds.map(book.word).nonNulls.toList();
    final known = words
        .where((w) => book.strengthOf(w.id).index >= Strength.familiar.index)
        .length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        padding: const EdgeInsets.all(18),
        onTap: () => context.push<void>(ListPage(listId: list.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(list.name, style: context.text.headlineSmall),
            const SizedBox(height: 4),
            Text(
              words.isEmpty
                  ? 'No words yet'
                  : words.map((w) => w.term).join(', '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: context.colors.onSurfaceVariant,
              ),
            ),
            if (words.isNotEmpty) ...[
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: known / words.length,
                minHeight: 4,
              ),
              const SizedBox(height: 6),
              Text(
                '$known of ${words.length} known well',
                style: context.text.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
