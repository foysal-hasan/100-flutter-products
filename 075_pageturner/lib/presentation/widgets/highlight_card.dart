import 'package:pageturner/core/core.dart';

import '../../domain/annotations.dart';
import '../../domain/book.dart';
import '../cubits/settings_cubit.dart';
import '../pages/reader_page.dart';
import 'passage_sheet.dart';

/// A highlight that opens its place in the book and can be edited.
class HighlightCard extends StatelessWidget {
  const HighlightCard({
    super.key,
    required this.highlight,
    required this.book,
    this.showBook = true,
  });

  final Highlight highlight;
  final Book book;
  final bool showBook;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: AppCard(
      padding: EdgeInsets.zero,
      onTap: () =>
          context.push<void>(ReaderPage(bookId: book.id, openAt: highlight.at)),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 6, 6),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: highlight.color.color, width: 5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Text(
                highlight.quoteFrom(book),
                style: TextStyle(
                  fontFamily: PageFont.serif.family,
                  fontSize: 17,
                  height: 1.45,
                  color: context.colors.onSurface,
                ),
              ),
            ),
            if (highlight.note.isNotEmpty) ...[
              const SizedBox(height: Gap.sm),
              Text(highlight.note, style: context.text.titleSmall),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    showBook
                        ? '${book.title} · ${Fmt.dayMonth(highlight.createdAt)}'
                        : book.chapters[highlight.chapter].title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Edit highlight',
                  onPressed: () => context.sheet<void>(
                    (_) => PassageSheet(book: book, existing: highlight),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
