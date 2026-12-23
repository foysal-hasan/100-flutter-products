import 'package:wordsmith/core/core.dart';

import '../../domain/word.dart';
import '../../domain/word_book.dart';
import '../book_context.dart';
import '../widgets/quiz_setup_sheet.dart';
import '../widgets/word_tile.dart';
import 'list_form_sheet.dart';
import 'review_page.dart';

enum _Order {
  custom('My order'),
  alphabetical('A to Z'),
  weakest('Weakest first');

  const _Order(this.label);
  final String label;
}

class ListPage extends StatefulWidget {
  const ListPage({super.key, required this.listId});

  final String listId;

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  _Order _order = _Order.custom;

  void _save(WordList list) =>
      context.read<CollectionCubit<WordList>>().update(list);

  void _removeWord(WordList list, Word word) {
    _save(list.toggled(word.id));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${word.term} removed'),
          persist: false,
          action: SnackBarAction(label: 'Undo', onPressed: () => _save(list)),
        ),
      );
  }

  List<Word> _sorted(WordList list, WordBook book) {
    final words = list.wordIds.map(book.word).nonNulls.toList();
    return switch (_order) {
      _Order.custom => words,
      _Order.alphabetical => words..sort((a, b) => a.term.compareTo(b.term)),
      _Order.weakest =>
        words..sort(
          (a, b) => (book.reviews[a.id]?.intervalDays ?? -1).compareTo(
            book.reviews[b.id]?.intervalDays ?? -1,
          ),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final list = book.lists.where((l) => l.id == widget.listId).firstOrNull;
    if (list == null) return Scaffold(appBar: AppBar());
    final words = _sorted(list, book);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Add words',
            onPressed: () =>
                context.sheet<void>((_) => _WordPicker(listId: list.id)),
            icon: const Icon(Icons.playlist_add_rounded),
          ),
          IconButton(
            tooltip: 'Edit list',
            onPressed: () => ListFormSheet.show(context, list: list),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete list',
            onPressed: () {
              context
                ..removeWithUndo(list, 'List deleted')
                ..pop<void>();
            },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      bottomNavigationBar: words.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          context.push<void>(ReviewPage(words: words)),
                      child: const Text('Flashcards'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => QuizSetupSheet.show(
                        context,
                        pool: words,
                        source: list.name,
                      ),
                      child: const Text('Quiz'),
                    ),
                  ),
                ],
              ),
            ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(list.name, style: context.text.displaySmall),
                  if (list.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        list.description,
                        style: context.text.bodyLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  ChoiceChips<_Order>(
                    values: _Order.values,
                    selected: _order,
                    labelOf: (o) => o.label,
                    onSelected: (o) => setState(() => _order = o),
                  ),
                ],
              ),
            ),
          ),
          if (words.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.bookmark_border_rounded,
                title: 'Empty list',
                message: 'Pick words here, or save them from any entry.',
                actionLabel: 'Add words',
                onAction: () =>
                    context.sheet<void>((_) => _WordPicker(listId: list.id)),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverReorderableList(
                itemCount: words.length,
                onReorderItem: (from, to) {
                  final ids = [...list.wordIds];
                  ids.insert(to, ids.removeAt(from));
                  _save(list.withWords(ids));
                },
                itemBuilder: (context, i) => Material(
                  key: ValueKey(words[i].id),
                  color: context.colors.surface,
                  child: Dismissible(
                    key: ValueKey('dismiss_${words[i].id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: context.colors.error,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: Icon(
                        Icons.remove_circle_outline_rounded,
                        color: context.colors.onError,
                      ),
                    ),
                    onDismissed: (_) => _removeWord(list, words[i]),
                    child: WordTile(
                      word: words[i],
                      trailing: _order == _Order.custom
                          ? ReorderableDragStartListener(
                              index: i,
                              child: Tooltip(
                                message: 'Drag to reorder',
                                child: Icon(
                                  Icons.drag_handle_rounded,
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WordPicker extends StatefulWidget {
  const _WordPicker({required this.listId});

  final String listId;

  @override
  State<_WordPicker> createState() => _WordPickerState();
}

class _WordPickerState extends State<_WordPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<WordList>>();
    final list = cubit.byId(widget.listId);
    if (list == null) return const SizedBox.shrink();
    final words = searchWords(
      context.watch<CollectionCubit<Word>>().items,
      _query,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Add words', style: context.text.headlineSmall),
        const SizedBox(height: 14),
        SearchField(onChanged: (v) => setState(() => _query = v)),
        const SizedBox(height: 8),
        for (final w in words.take(30))
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(w.term, style: context.text.titleMedium),
            subtitle: Text(
              w.definition,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            value: list.wordIds.contains(w.id),
            onChanged: (_) => cubit.update(list.toggled(w.id)),
          ),
        if (words.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('No matching words', textAlign: TextAlign.center),
          )
        else if (words.length > 30)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              '${words.length - 30} more, search to find them',
              textAlign: TextAlign.center,
              style: context.text.bodySmall,
            ),
          ),
      ],
    );
  }
}
