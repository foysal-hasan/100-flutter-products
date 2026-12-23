import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../../domain/habit.dart';
import '../../domain/progress.dart';
import '../cubits/settings_cubit.dart';
import '../library_context.dart';
import '../widgets/book_cover.dart';
import '../widgets/highlight_card.dart';
import '../widgets/review_sheet.dart';
import '../widgets/shelf_sheets.dart';
import 'reader_page.dart';

class BookPage extends StatelessWidget {
  const BookPage({super.key, required this.bookId});

  final String bookId;

  Future<void> _restart(BuildContext context, ReadingProgress progress) async {
    final confirmed = await context.confirm(
      title: 'Start again from page one?',
      message: 'Highlights and bookmarks stay. Your progress is cleared.',
      action: 'Start again',
    );
    if (confirmed && context.mounted) {
      context.saveProgress(progress.restarted());
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watch<CollectionCubit<Book>>().byId(bookId);
    if (book == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.menu_book_rounded,
          title: 'Book unavailable',
        ),
      );
    }
    final progress = context.progressOf(book.id);
    final speed = context.speed;
    final left = minutesFor(book.wordsAfter(progress.position), speed);
    final highlights = context.highlightsOf(book.id);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Shelves',
            onPressed: () =>
                context.sheet<void>((_) => ShelvesSheet(bookId: book.id)),
            icon: const Icon(Icons.shelves),
          ),
          if (progress.status != ReadingStatus.unread)
            IconButton(
              tooltip: 'Start again',
              onPressed: () => _restart(context, progress),
              icon: const Icon(Icons.restart_alt_rounded),
            ),
          IconButton(
            tooltip: book.isInLibrary
                ? 'Remove from library'
                : 'Add to library',
            onPressed: () => context.toggleInLibrary(book),
            icon: Icon(
              book.isInLibrary
                  ? Icons.library_add_check_rounded
                  : Icons.library_add_outlined,
              color: book.isInLibrary ? context.colors.primary : null,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(20),
        child: FilledButton(
          onPressed: () => context.push<void>(ReaderPage(bookId: book.id)),
          child: Text(switch (progress.status) {
            ReadingStatus.unread => 'Start reading',
            ReadingStatus.reading => 'Continue, $left min left',
            ReadingStatus.finished => 'Read again',
          }),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Center(child: SizedBox(width: 168, child: BookCover(book))),
          const SizedBox(height: Gap.xl),
          Text(
            book.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: PageFont.serif.family,
              fontWeight: FontWeight.w700,
              fontSize: 28,
              height: 1.15,
              color: context.colors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            book.author,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          _Facts(book: book, minutes: minutesFor(book.words, speed)),
          if (progress.status != ReadingStatus.unread) ...[
            const SizedBox(height: Gap.lg),
            LinearProgressIndicator(
              value: progress.fraction(book),
              minHeight: 6,
              borderRadius: BorderRadius.circular(6),
              backgroundColor: context.colors.outlineVariant,
            ),
            const SizedBox(height: Gap.sm),
            Text(
              progress.finishedAt != null
                  ? 'Finished on ${Fmt.date(progress.finishedAt!)}'
                  : '${Fmt.percent(progress.fraction(book))} read · '
                        'last opened ${Fmt.ago(progress.lastReadAt!)}',
              style: context.text.bodySmall,
            ),
          ],
          const SizedBox(height: Gap.lg),
          Text(
            book.blurb,
            style: context.text.bodyLarge?.copyWith(height: 1.5),
          ),
          if (book.stars > 0 || progress.status == ReadingStatus.finished) ...[
            SectionHeader(
              'Your review',
              actionLabel: book.stars == 0 ? 'Write' : 'Edit',
              onAction: () => context.sheet<void>((_) => ReviewSheet(book)),
            ),
            RatingStars(book.stars.toDouble(), size: 22),
            if (book.review.isNotEmpty) ...[
              const SizedBox(height: Gap.sm),
              Text(book.review, style: context.text.bodyLarge),
            ],
          ],
          if (highlights.isNotEmpty) ...[
            SectionHeader('Highlights (${highlights.length})'),
            for (final h in highlights)
              HighlightCard(highlight: h, book: book, showBook: false),
          ],
          const SectionHeader('Contents'),
          for (final (i, chapter) in book.chapters.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(chapter.title),
              trailing: Text('${minutesFor(chapter.words, speed)} min'),
              onTap: () => context.push<void>(
                ReaderPage(bookId: book.id, openAt: Locator(i, 0)),
              ),
            ),
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.book, required this.minutes});

  final Book book;
  final int minutes;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (value, label) in [
        (book.communityStars.toStringAsFixed(1), 'Readers'),
        (readingTime(minutes), 'At your pace'),
        (book.genre, '${book.year}'),
      ])
        Expanded(
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value, style: context.text.titleMedium),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
