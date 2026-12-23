import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../library_context.dart';
import '../widgets/book_grid.dart';
import '../widgets/shelf_sheets.dart';

class ShelfPage extends StatelessWidget {
  const ShelfPage({super.key, required this.shelfId});

  final String shelfId;

  @override
  Widget build(BuildContext context) {
    final shelf = context.watch<CollectionCubit<Shelf>>().byId(shelfId);
    if (shelf == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.shelves,
          title: 'This shelf was removed',
        ),
      );
    }
    final all = context.all<Book>();
    final byId = {for (final b in all) b.id: b};
    final books = [for (final id in shelf.bookIds) ?byId[id]];
    return Scaffold(
      appBar: AppBar(
        title: Text(shelf.name),
        actions: [
          IconButton(
            tooltip: 'Choose books',
            onPressed: () =>
                context.sheet<void>((_) => _BookPicker(shelfId: shelf.id)),
            icon: const Icon(Icons.library_add_outlined),
          ),
          IconButton(
            tooltip: 'Rename shelf',
            onPressed: () =>
                context.sheet<void>((_) => ShelfForm(existing: shelf)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete shelf',
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(shelf, '"${shelf.name}" removed'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: books.isEmpty
          ? EmptyState(
              icon: Icons.shelves,
              title: 'An empty shelf',
              actionLabel: 'Choose books',
              onAction: () =>
                  context.sheet<void>((_) => _BookPicker(shelfId: shelf.id)),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [BookGrid(books)],
            ),
    );
  }
}

class _BookPicker extends StatelessWidget {
  const _BookPicker({required this.shelfId});

  final String shelfId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Shelf>>();
    final shelf = cubit.byId(shelfId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Choose books', style: context.text.titleLarge),
        if (shelf != null)
          for (final book in context.all<Book>())
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(book.title),
              subtitle: Text(book.author),
              value: shelf.bookIds.contains(book.id),
              onChanged: (_) => cubit.update(shelf.toggled(book.id)),
            ),
      ],
    );
  }
}
