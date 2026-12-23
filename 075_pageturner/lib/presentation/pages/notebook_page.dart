import 'package:flutter/services.dart';
import 'package:pageturner/core/core.dart';

import '../../domain/annotations.dart';
import '../../domain/book.dart';
import '../../domain/vocabulary.dart';
import '../library_context.dart';
import '../widgets/highlight_card.dart';
import '../widgets/word_tile.dart';
import 'practice_page.dart';

enum _Tab { highlights, words }

/// Every highlight and every collected word.
class NotebookPage extends StatefulWidget {
  const NotebookPage({super.key});

  @override
  State<NotebookPage> createState() => _NotebookPageState();
}

class _NotebookPageState extends State<NotebookPage> {
  _Tab _tab = _Tab.highlights;

  Future<void> _export() async {
    final text = highlightsToMarkdown(
      context.store<Highlight>().items,
      context.store<Book>().items,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) context.toast('Notes copied as Markdown');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Notebook'),
      actions: [
        if (_tab == _Tab.highlights)
          IconButton(
            tooltip: 'Copy as Markdown',
            onPressed: context.all<Highlight>().isEmpty ? null : _export,
            icon: const Icon(Icons.copy_all_rounded),
          ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        SegmentedButton<_Tab>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: _Tab.highlights, label: Text('Highlights')),
            ButtonSegment(value: _Tab.words, label: Text('Words')),
          ],
          selected: {_tab},
          onSelectionChanged: (s) => setState(() => _tab = s.first),
        ),
        const SizedBox(height: Gap.lg),
        _tab == _Tab.highlights ? const _Highlights() : const _Words(),
      ],
    ),
  );
}

class _Highlights extends StatefulWidget {
  const _Highlights();

  @override
  State<_Highlights> createState() => _HighlightsState();
}

class _HighlightsState extends State<_Highlights> {
  String? _bookId;

  @override
  Widget build(BuildContext context) {
    final books = {for (final b in context.all<Book>()) b.id: b};
    final all =
        context
            .all<Highlight>()
            .where((h) => books.containsKey(h.bookId))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (all.isEmpty) {
      return const EmptyState(
        icon: Icons.border_color_rounded,
        title: 'No highlights yet',
        message: 'Press and hold a sentence while reading to keep it.',
      );
    }
    final sources = {for (final h in all) h.bookId};
    final bookId = sources.contains(_bookId) ? _bookId : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceChips<String?>(
          values: [null, ...sources],
          selected: bookId,
          labelOf: (id) => id == null ? 'All books' : books[id]!.title,
          onSelected: (id) => setState(() => _bookId = id),
        ),
        const SizedBox(height: Gap.lg),
        for (final h in all)
          if (bookId == null || h.bookId == bookId)
            HighlightCard(highlight: h, book: books[h.bookId]!),
      ],
    );
  }
}

class _Words extends StatelessWidget {
  const _Words();

  @override
  Widget build(BuildContext context) {
    final words = [...context.all<Word>()]
      ..sort((a, b) => a.id.compareTo(b.id));
    if (words.isEmpty) {
      return const EmptyState(
        icon: Icons.style_outlined,
        title: 'No words yet',
        message: 'Press and hold a word while reading to look it up.',
      );
    }
    final due = dueWords(words, DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: due.isEmpty
              ? null
              : () => context.push<void>(const PracticePage()),
          icon: const Icon(Icons.style_outlined),
          label: Text(
            due.isEmpty
                ? 'Nothing due today'
                : 'Practise ${due.length} '
                      '${due.length == 1 ? 'word' : 'words'}',
          ),
        ),
        const SizedBox(height: Gap.sm),
        for (final word in words) WordTile(word),
      ],
    );
  }
}
