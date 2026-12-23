import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../room_scope.dart';
import '../widgets/note_sheet.dart';
import '../widgets/note_tile.dart';
import 'library_page.dart';

enum _Filter { all, quotes, thoughts }

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  final _search = TextEditingController();
  _Filter _filter = _Filter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final book = await context.push<Book>(const LibraryPage(isPicker: true));
    if (book != null && mounted) await showNoteSheet(context, book: book);
  }

  @override
  Widget build(BuildContext context) {
    final room = context.watchRoom();
    final needle = _search.text.trim().toLowerCase();
    final notes = [
      for (final n in room.notes)
        if (room.book(n.bookId) case final book?)
          if ('${n.text} ${book.title}'.toLowerCase().contains(needle) &&
              (_filter == _Filter.all ||
                  n.isQuote == (_filter == _Filter.quotes)))
            (note: n, book: book),
    ]..sort((a, b) => b.note.createdAt.compareTo(a.note.createdAt));
    return Scaffold(
      appBar: AppBar(title: const Text('Journal')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.onPrimary,
        heroTag: 'note',
        onPressed: _add,
        icon: const Icon(Icons.edit_rounded),
        label: const Text('New note'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        children: [
          SearchField(
            controller: _search,
            hint: 'Search your notes',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: Gap.md),
          ChoiceChips<_Filter>(
            values: _Filter.values,
            selected: _filter,
            labelOf: (f) => switch (f) {
              _Filter.all => 'All',
              _Filter.quotes => 'Quotes',
              _Filter.thoughts => 'Thoughts',
            },
            onSelected: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: Gap.lg),
          if (notes.isEmpty)
            EmptyState(
              icon: Icons.format_quote_rounded,
              title: room.notes.isEmpty
                  ? 'Your journal is blank'
                  : 'Nothing matches',
              message: 'Quotes and thoughts are visible only to you.',
              actionLabel: room.notes.isEmpty ? null : 'Clear search',
              onAction: () => setState(() {
                _search.clear();
                _filter = _Filter.all;
              }),
            ),
          for (final n in notes)
            NoteTile(key: ValueKey(n.note.id), note: n.note, book: n.book),
        ],
      ),
    );
  }
}
