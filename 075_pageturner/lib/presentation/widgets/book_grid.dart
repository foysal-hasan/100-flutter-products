import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../../domain/progress.dart';
import '../library_context.dart';
import '../pages/book_page.dart';
import 'book_cover.dart';

/// Covers with progress underneath.
class BookGrid extends StatelessWidget {
  const BookGrid(this.books, {super.key});

  final List<Book> books;

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    padding: EdgeInsets.zero,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 180,
      childAspectRatio: .56,
      mainAxisSpacing: Gap.lg,
      crossAxisSpacing: 20,
    ),
    itemCount: books.length,
    itemBuilder: (context, i) {
      final book = books[i];
      final progress = context.progressOf(book.id);
      return InkWell(
        onTap: () => context.push<void>(BookPage(bookId: book.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookCover(book),
            const SizedBox(height: 10),
            switch (progress.status) {
              ReadingStatus.reading => Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: progress.fraction(book),
                      minHeight: 4,
                      borderRadius: BorderRadius.circular(4),
                      backgroundColor: context.colors.outlineVariant,
                    ),
                  ),
                  const SizedBox(width: Gap.sm),
                  Text(
                    Fmt.percent(progress.fraction(book)),
                    style: context.text.labelSmall,
                  ),
                ],
              ),
              ReadingStatus.finished => Row(
                spacing: 4,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 15,
                    color: context.colors.tertiary,
                  ),
                  Text('Finished', style: context.text.labelSmall),
                ],
              ),
              ReadingStatus.unread => Text(
                book.genre,
                maxLines: 1,
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            },
          ],
        ),
      );
    },
  );
}
