import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../../domain/progress.dart';
import '../cubits/settings_cubit.dart';
import '../library_context.dart';
import '../pages/book_page.dart';
import '../widgets/book_cover.dart';
import '../widgets/review_sheet.dart';

/// Shown after the last page: rate the book and find the next one.
class EndPage extends StatelessWidget {
  const EndPage({super.key, required this.book, required this.theme});

  final Book book;
  final PageTheme theme;

  @override
  Widget build(BuildContext context) {
    final next =
        context
            .all<Book>()
            .where(
              (b) =>
                  b.id != book.id &&
                  context.progressOf(b.id).status == ReadingStatus.unread,
            )
            .toList()
          ..sort((a, b) {
            final byGenre = (b.genre == book.genre ? 1 : 0).compareTo(
              a.genre == book.genre ? 1 : 0,
            );
            return byGenre != 0
                ? byGenre
                : b.communityStars.compareTo(a.communityStars);
          });
    final ink = theme.ink;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      children: [
        const SizedBox(height: Gap.xl),
        Text(
          'The end',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: PageFont.serif.family,
            fontWeight: FontWeight.w700,
            fontSize: 38,
            color: ink,
          ),
        ),
        const SizedBox(height: Gap.sm),
        Text(
          'You finished ${book.title} by ${book.author}.',
          textAlign: TextAlign.center,
          style: context.text.bodyLarge?.copyWith(color: ink),
        ),
        const SizedBox(height: Gap.xl),
        Center(
          child: RatingStars(
            book.stars.toDouble(),
            size: 40,
            onChanged: (stars) =>
                context.store<Book>().update(book.copyWith(stars: stars)),
          ),
        ),
        const SizedBox(height: Gap.sm),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: ink),
          onPressed: () => context.sheet<void>((_) => ReviewSheet(book)),
          child: Text(book.review.isEmpty ? 'Write a review' : 'Edit review'),
        ),
        if (next.isNotEmpty) ...[
          const SizedBox(height: Gap.xl),
          Text(
            'Read next',
            style: context.text.titleLarge?.copyWith(color: ink),
          ),
          const SizedBox(height: Gap.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.lg,
            children: [
              for (final suggestion in next.take(3))
                Expanded(
                  child: InkWell(
                    onTap: () =>
                        context.push<void>(BookPage(bookId: suggestion.id)),
                    child: BookCover(suggestion),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
