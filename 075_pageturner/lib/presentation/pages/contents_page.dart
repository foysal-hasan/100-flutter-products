import 'package:pageturner/core/core.dart';

import '../../domain/annotations.dart';
import '../../domain/book.dart';
import '../../domain/habit.dart';
import '../cubits/settings_cubit.dart';
import '../library_context.dart';

/// Chapters, bookmarks and highlights of one book. Pops with the chosen place.
class ContentsPage extends StatelessWidget {
  const ContentsPage({super.key, required this.bookId, required this.current});

  final String bookId;

  /// Chapter being read.
  final int current;

  @override
  Widget build(BuildContext context) {
    final book = context.watch<CollectionCubit<Book>>().byId(bookId)!;
    final speed = context.speed;
    final marks =
        context.all<Bookmark>().where((b) => b.bookId == bookId).toList()
          ..sort((a, b) => a.at.compareTo(b.at));
    final highlights = context.highlightsOf(bookId);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(book.title),
          bottom: TabBar(
            tabs: [
              const Tab(text: 'Chapters'),
              Tab(text: 'Bookmarks ${marks.length}'),
              Tab(text: 'Notes ${highlights.length}'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.symmetric(vertical: Gap.sm),
              children: [
                for (final (i, chapter) in book.chapters.indexed)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    leading: Text(
                      '${i + 1}',
                      style: context.text.titleLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    title: Text(
                      chapter.title,
                      style: TextStyle(
                        fontFamily: PageFont.serif.family,
                        fontWeight: FontWeight.w700,
                        color: i == current ? context.colors.primary : null,
                      ),
                    ),
                    subtitle: Text(
                      '${minutesFor(chapter.words, speed)} min · '
                      '${Fmt.percent(book.fractionAt(Locator(i, 0)))}',
                    ),
                    trailing: i == current
                        ? Icon(
                            Icons.auto_stories_rounded,
                            color: context.colors.primary,
                          )
                        : null,
                    onTap: () => context.pop(Locator(i, 0)),
                  ),
              ],
            ),
            marks.isEmpty
                ? const EmptyState(
                    icon: Icons.bookmark_outline_rounded,
                    title: 'No bookmarks',
                    message: 'Tap the ribbon while reading to mark a page.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    children: [
                      for (final mark in marks)
                        _PlaceCard(
                          heading: book.chapters[mark.at.chapter].title,
                          text: book.chapters[mark.at.chapter].text.substring(
                            mark.at.offset,
                          ),
                          color: context.colors.primary,
                          removeLabel: 'Remove bookmark',
                          onOpen: () => context.pop(mark.at),
                          onRemove: () =>
                              context.removeWithUndo(mark, 'Bookmark removed'),
                        ),
                    ],
                  ),
            highlights.isEmpty
                ? const EmptyState(
                    icon: Icons.border_color_rounded,
                    title: 'No highlights',
                    message: 'Press and hold a sentence to keep it.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    children: [
                      for (final h in highlights)
                        _PlaceCard(
                          heading: h.note.isEmpty
                              ? book.chapters[h.chapter].title
                              : h.note,
                          text: h.quoteFrom(book),
                          color: h.color.color,
                          removeLabel: 'Remove highlight',
                          onOpen: () => context.pop(h.at),
                          onRemove: () =>
                              context.removeWithUndo(h, 'Highlight removed'),
                        ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    required this.heading,
    required this.text,
    required this.color,
    required this.removeLabel,
    required this.onOpen,
    required this.onRemove,
  });

  final String heading;
  final String text;
  final Color color;
  final String removeLabel;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: AppCard(
      padding: EdgeInsets.zero,
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: color, width: 4)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(heading, style: context.text.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: PageFont.serif.family,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: removeLabel,
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
      ),
    ),
  );
}
