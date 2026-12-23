import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../room_actions.dart';
import '../room_scope.dart';
import '../widgets/book_cover.dart';
import 'add_book_page.dart';
import 'book_page.dart';

enum _Order {
  rating('Best rated'),
  short('Shortest'),
  recent('Most recent'),
  title('Title');

  const _Order(this.label);

  final String label;
}

/// Book search. With [isPicker] a tap pops with the book.
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, this.isPicker = false});

  final bool isPicker;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final _search = TextEditingController();
  String _genre = 'All';
  _Order _order = _Order.rating;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Book> _visible(List<Book> books) {
    final words = _search.text.trim().toLowerCase().split(RegExp(r'\s+'));
    return books
        .where(
          (b) =>
              (_genre == 'All' || b.genre == _genre) &&
              words.every(
                '${b.title} ${b.author} ${b.genre}'.toLowerCase().contains,
              ),
        )
        .toList()
      ..sort(
        (a, b) => switch (_order) {
          _Order.rating => b.rating().compareTo(a.rating()),
          _Order.short => a.pages.compareTo(b.pages),
          _Order.recent => b.year.compareTo(a.year),
          _Order.title => a.title.compareTo(b.title),
        },
      );
  }

  void _open(Book book) => widget.isPicker
      ? context.pop(book)
      : context.push<void>(BookPage(bookId: book.id));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.isPicker ? 'Choose a book' : 'Library'),
      actions: [
        PopupMenuButton<_Order>(
          tooltip: 'Sort books',
          initialValue: _order,
          onSelected: (o) => setState(() => _order = o),
          icon: const Icon(Icons.swap_vert_rounded),
          itemBuilder: (_) => [
            for (final o in _Order.values)
              PopupMenuItem(value: o, child: Text(o.label)),
          ],
        ),
        IconButton(
          tooltip: 'Add a book',
          onPressed: () => context.push<void>(const AddBookPage()),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Book>(
      builder: (context, items) {
        final room = context.watchRoom();
        final books = _visible(items);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            SearchField(
              controller: _search,
              hint: 'Title, author or genre',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<String>(
              values: [
                'All',
                ...{for (final b in items) b.genre},
              ],
              selected: _genre,
              onSelected: (g) => setState(() => _genre = g),
            ),
            const SizedBox(height: Gap.lg),
            if (books.isEmpty)
              EmptyState(
                icon: Icons.menu_book_rounded,
                title: 'Not in the library yet',
                message: 'Add it yourself in a few seconds.',
                actionLabel: 'Clear search',
                onAction: () => setState(() {
                  _search.clear();
                  _genre = 'All';
                }),
              ),
            for (final b in books)
              _BookTile(
                book: b,
                entry: room.entry(b.id),
                isPicker: widget.isPicker,
                onTap: () => _open(b),
              ),
          ],
        );
      },
    ),
  );
}

class _BookTile extends StatelessWidget {
  const _BookTile({
    required this.book,
    required this.entry,
    required this.isPicker,
    required this.onTap,
  });

  final Book book;
  final ShelfEntry? entry;
  final bool isPicker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          BookCover(book: book, width: 60),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleLarge?.copyWith(fontSize: 18),
                ),
                Text(book.author, style: context.text.bodyMedium),
                const SizedBox(height: 4),
                Text(
                  '${book.genre} · ${book.pages} pages · ${book.rating().toStringAsFixed(1)} stars',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (!isPicker)
            entry == null
                ? IconButton(
                    tooltip: 'Want to read',
                    onPressed: () => context.setStatus(book, ShelfStatus.want),
                    icon: const Icon(Icons.bookmark_add_outlined),
                  )
                : Padding(
                    padding: const EdgeInsets.all(12),
                    child: Icon(
                      entry!.status.icon,
                      color: context.colors.primary,
                      semanticLabel: entry!.status.label,
                    ),
                  ),
        ],
      ),
    ),
  );
}
