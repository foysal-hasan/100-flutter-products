import 'package:wordsmith/core/core.dart';

import '../../domain/sentence.dart';
import '../../domain/word.dart';
import '../book_context.dart';
import '../widgets/editorial.dart';
import '../widgets/sentence_sheet.dart';
import 'word_page.dart';

/// Every sentence the reader wrote, newest first.
class NotebookPage extends StatefulWidget {
  const NotebookPage({super.key});

  @override
  State<NotebookPage> createState() => _NotebookPageState();
}

class _NotebookPageState extends State<NotebookPage> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final query = _query.text.trim().toLowerCase();
    return Scaffold(
      appBar: AppBar(title: const Text('Notebook')),
      body: CollectionView<Sentence>(
        empty: const EmptyState(
          icon: Icons.edit_note_rounded,
          title: 'Your notebook is empty',
          message: 'Write a sentence with the word of the day to begin.',
        ),
        builder: (context, all) {
          final shown =
              all.where((s) => s.text.toLowerCase().contains(query)).toList()
                ..sort((a, b) => b.at.compareTo(a.at));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              SearchField(
                controller: _query,
                hint: 'Search your sentences',
                onChanged: (_) => setState(() {}),
              ),
              if (shown.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matches',
                  actionLabel: 'Clear search',
                  onAction: () => setState(_query.clear),
                ),
              for (final s in shown)
                if (book.word(s.wordId) case final Word word?)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Kicker(Fmt.weekday(s.at))),
                            IconButton(
                              tooltip: 'Edit sentence',
                              onPressed: () =>
                                  SentenceSheet.show(context, word, s),
                              icon: const Icon(Icons.edit_outlined, size: 19),
                            ),
                          ],
                        ),
                        PullQuote(
                          s.text,
                          highlight: findUse(s.text, word.term),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.only(left: 19),
                          ),
                          onPressed: () =>
                              context.push<void>(WordPage(wordId: word.id)),
                          child: Text('See ${word.term}'),
                        ),
                      ],
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
