import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../../domain/progress.dart';
import '../library_context.dart';
import '../widgets/book_cover.dart';
import '../widgets/book_grid.dart';
import '../widgets/shelf_sheets.dart';
import 'shelf_page.dart';

enum _Order { recent, title, author }

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  ReadingStatus? _status;
  _Order _order = _Order.recent;
  String _query = '';

  static const _orderLabels = {
    _Order.recent: 'Recently read',
    _Order.title: 'By title',
    _Order.author: 'By author',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Library'),
      actions: [
        PopupMenuButton<_Order>(
          tooltip: 'Sort books',
          initialValue: _order,
          icon: const Icon(Icons.swap_vert_rounded),
          onSelected: (o) => setState(() => _order = o),
          itemBuilder: (_) => [
            for (final MapEntry(key: order, value: label)
                in _orderLabels.entries)
              PopupMenuItem(value: order, child: Text(label)),
          ],
        ),
        IconButton(
          tooltip: 'New shelf',
          onPressed: () => context.sheet<void>((_) => const ShelfForm()),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: CollectionView<Book>(
      builder: (context, all) {
        final progress = {
          for (final p in context.all<ReadingProgress>()) p.id: p,
        };
        ReadingStatus statusOf(Book b) =>
            progress[b.id]?.status ?? ReadingStatus.unread;
        final books = all.where((b) => b.isInLibrary).toList();
        final shown =
            books
                .where(
                  (b) =>
                      b.matches(_query) &&
                      (_status == null || statusOf(b) == _status),
                )
                .toList()
              ..sort(
                (a, b) => switch (_order) {
                  _Order.title => a.title.compareTo(b.title),
                  _Order.author => a.author.compareTo(b.author),
                  _Order.recent =>
                    (progress[b.id]?.lastReadAt ?? DateTime(0)).compareTo(
                      progress[a.id]?.lastReadAt ?? DateTime(0),
                    ),
                },
              );
        final isFiltered = _status != null || _query.trim().isNotEmpty;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            SearchField(
              hint: 'Title, author or genre',
              onChanged: (q) => setState(() => _query = q),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<ReadingStatus?>(
              values: const [null, ...ReadingStatus.values],
              selected: _status,
              labelOf: (s) => s == null
                  ? 'All ${books.length}'
                  : '${s.label} ${books.where((b) => statusOf(b) == s).length}',
              onSelected: (s) => setState(() => _status = s),
            ),
            if (!isFiltered) _Shelves(all),
            const SizedBox(height: Gap.xl),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.menu_book_rounded,
                title: isFiltered ? 'No book fits' : 'Your library is empty',
                message: isFiltered
                    ? 'Try another word or status.'
                    : 'Add a few stories to begin.',
                actionLabel: isFiltered ? 'Show all books' : 'Discover books',
                onAction: isFiltered
                    ? () => setState(() {
                        _status = null;
                        _query = '';
                      })
                    : () => AppShell.goTo(context, 2),
              )
            else
              BookGrid(shown),
          ],
        );
      },
    ),
  );
}

class _Shelves extends StatelessWidget {
  const _Shelves(this.books);

  final List<Book> books;

  @override
  Widget build(BuildContext context) {
    final byId = {for (final b in books) b.id: b};
    final shelves = context.all<Shelf>();
    if (shelves.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Gap.lg),
      child: SizedBox(
        height: 128,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: shelves.length,
          separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
          itemBuilder: (context, i) {
            final shelf = shelves[i];
            return SizedBox(
              width: 200,
              child: AppCard(
                padding: const EdgeInsets.all(Gap.md),
                onTap: () => context.push<void>(ShelfPage(shelfId: shelf.id)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Row(
                        spacing: Gap.sm,
                        children: [
                          for (final id in shelf.bookIds.take(3))
                            if (byId[id] case final book?) BookCover(book),
                          if (shelf.bookIds.isEmpty) const Icon(Icons.shelves),
                        ],
                      ),
                    ),
                    const SizedBox(height: Gap.sm),
                    Text(
                      shelf.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
