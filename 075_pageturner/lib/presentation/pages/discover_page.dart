import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../../domain/habit.dart';
import '../cubits/settings_cubit.dart';
import '../library_context.dart';
import '../widgets/book_cover.dart';
import 'book_page.dart';

enum _Length { any, short, long }

/// The whole catalogue, with a featured book and filters.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  String _query = '';
  String? _genre;
  _Length _length = _Length.any;

  void _clear() => setState(() {
    _query = '';
    _genre = null;
    _length = _Length.any;
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Discover')),
    body: CollectionView<Book>(
      builder: (context, books) {
        final speed = context.speed;
        final genres = {for (final b in books) b.genre}.toList()..sort();
        final ranked = [...books]
          ..sort((a, b) => b.communityStars.compareTo(a.communityStars));
        // "Short" means it fits into two minutes at the reader's own pace.
        bool fits(Book b) {
          final isShort = minutesFor(b.words, speed) <= 2;
          return switch (_length) {
            _Length.any => true,
            _Length.short => isShort,
            _Length.long => !isShort,
          };
        }

        final shown = ranked
            .where(
              (b) =>
                  b.matches(_query) &&
                  (_genre == null || b.genre == _genre) &&
                  fits(b),
            )
            .toList();
        final isIdle =
            _query.trim().isEmpty && _genre == null && _length == _Length.any;
        final featured = ranked.where((b) => !b.isInLibrary).firstOrNull;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            SearchField(
              hint: 'Title, author or genre',
              onChanged: (q) => setState(() => _query = q),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<String?>(
              values: [null, ...genres],
              selected: _genre,
              labelOf: (g) => g ?? 'Every genre',
              onSelected: (g) => setState(() => _genre = g),
            ),
            const SizedBox(height: Gap.sm),
            ChoiceChips<_Length>(
              values: _Length.values,
              selected: _length,
              labelOf: (l) => switch (l) {
                _Length.any => 'Any length',
                _Length.short => 'One tram ride',
                _Length.long => 'Settle in',
              },
              onSelected: (l) => setState(() => _length = l),
            ),
            if (isIdle && featured != null) _Featured(featured),
            SectionHeader(
              isIdle ? 'Loved by readers' : '${shown.length} books',
            ),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Nothing on these shelves',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final book in shown) _BookRow(book, speed: speed),
          ],
        );
      },
    ),
  );
}

class _Featured extends StatelessWidget {
  const _Featured(this.book);

  final Book book;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.xl),
    child: AppCard(
      color: context.colors.tertiary.withValues(alpha: .12),
      onTap: () => context.push<void>(BookPage(bookId: book.id)),
      child: Row(
        children: [
          SizedBox(width: 108, child: BookCover(book)),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Our pick',
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.tertiary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  book.title,
                  style: TextStyle(
                    fontFamily: PageFont.serif.family,
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    height: 1.15,
                    color: context.colors.onSurface,
                  ),
                ),
                const SizedBox(height: Gap.sm),
                Text(book.blurb, maxLines: 4, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _BookRow extends StatelessWidget {
  const _BookRow(this.book, {required this.speed});

  final Book book;
  final int speed;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: () => context.push<void>(BookPage(bookId: book.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.md),
      child: Row(
        children: [
          SizedBox(width: 60, child: BookCover(book)),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title, style: context.text.titleMedium),
                Text(
                  book.author,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${book.communityStars.toStringAsFixed(1)} stars · '
                  '${book.genre} · ${minutesFor(book.words, speed)} min',
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: book.isInLibrary
                ? 'Remove ${book.title}'
                : 'Add ${book.title}',
            onPressed: () => context.toggleInLibrary(book),
            icon: Icon(
              book.isInLibrary
                  ? Icons.check_circle_rounded
                  : Icons.add_circle_outline_rounded,
              color: book.isInLibrary ? context.colors.tertiary : null,
            ),
          ),
        ],
      ),
    ),
  );
}
