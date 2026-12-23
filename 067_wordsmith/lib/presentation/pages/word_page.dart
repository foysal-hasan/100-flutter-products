import 'package:wordsmith/core/core.dart';

import '../../domain/review.dart';
import '../../domain/word.dart';
import '../../domain/word_book.dart';
import '../book_context.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/editorial.dart';
import '../widgets/save_sheet.dart';
import '../widgets/sentence_sheet.dart';
import 'list_page.dart';
import 'root_page.dart';
import 'word_form_page.dart';

class WordPage extends StatefulWidget {
  const WordPage({super.key, required this.wordId});

  final String wordId;

  @override
  State<WordPage> createState() => _WordPageState();
}

class _WordPageState extends State<WordPage> {
  @override
  void initState() {
    super.initState();
    context.read<RecentWordsCubit>().open(widget.wordId);
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final word = book.word(widget.wordId);
    if (word == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.menu_book_outlined,
          title: 'Entry removed',
        ),
      );
    }
    final roots = word.rootIds.map(book.root).nonNulls.toList();
    final lists = book.lists.where((l) => l.wordIds.contains(word.id));
    final sentences = book.sentences.where((s) => s.wordId == word.id);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (word.isCustom) ...[
            IconButton(
              tooltip: 'Edit word',
              onPressed: () => context.push<void>(WordFormPage(word: word)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete word',
              onPressed: () {
                context
                  ..removeWithUndo(word, '${word.term} deleted')
                  ..pop<void>();
              },
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
          IconButton(
            tooltip: 'Save to list',
            onPressed: () => SaveSheet.show(context, word),
            icon: Icon(
              lists.isEmpty
                  ? Icons.bookmark_add_outlined
                  : Icons.bookmark_added_rounded,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          Kicker('${word.partOfSpeech}, ${word.level.description}'),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(word.term, style: context.text.displayMedium),
          ),
          if (context.settings.showPhonetic && word.phonetic.isNotEmpty)
            Text(
              word.phonetic,
              style: context.text.bodyLarge?.copyWith(
                fontStyle: FontStyle.italic,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 18),
          Text(word.definition, style: context.text.headlineSmall),
          if (word.example.isNotEmpty) ...[
            const SizedBox(height: 18),
            PullQuote(
              word.example,
              highlight: findUse(word.example, word.term),
            ),
          ],
          const SizedBox(height: 22),
          _Progress(book: book, word: word),
          if (word.synonyms.isNotEmpty)
            _Related('Synonyms', word.synonyms, book),
          if (word.antonyms.isNotEmpty)
            _Related('Opposites', word.antonyms, book),
          if (word.origin.isNotEmpty || roots.isNotEmpty) ...[
            const RuledHeader('Origin'),
            Text(
              word.origin,
              style: context.text.bodyLarge?.copyWith(height: 1.5),
            ),
            for (final root in roots)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: AppCard(
                  onTap: () => context.push<void>(RootPage(rootId: root.id)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: root.form,
                                style: context.text.titleLarge,
                              ),
                              TextSpan(text: '  ${root.meaning}'),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        '${book.familyOf(root.id).length} words',
                        style: context.text.bodySmall,
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
          ],
          RuledHeader(
            'Your sentences',
            actionLabel: 'Write',
            onAction: () => SentenceSheet.show(context, word),
          ),
          if (sentences.isEmpty)
            Text(
              'Nothing yet. Use it once and it is yours.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          for (final s in sentences)
            InkWell(
              onTap: () => SentenceSheet.show(context, word, s),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: PullQuote(s.text, highlight: findUse(s.text, word.term)),
              ),
            ),
          if (lists.isNotEmpty) ...[
            const RuledHeader('In your lists'),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final l in lists)
                  ActionChip(
                    avatar: const Icon(Icons.bookmark_outline_rounded),
                    label: Text(l.name),
                    onPressed: () => context.push<void>(ListPage(listId: l.id)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.book, required this.word});

  final WordBook book;
  final Word word;

  @override
  Widget build(BuildContext context) {
    final review = book.reviews[word.id];
    final strength = book.strengthOf(word.id);
    final days = review == null
        ? 0
        : (review.due.dateOnly.difference(book.now.dateOnly).inHours / 24)
              .round();
    return AppCard(
      child: Row(
        children: [
          StrengthMark(strength, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strength.label, style: context.text.titleSmall),
                Text(
                  review == null
                      ? 'Not in your reviews yet'
                      : days <= 0
                      ? 'Due for review today'
                      : 'Next review in ${waitLabel(days)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (review == null)
            TextButton(
              onPressed: () {
                context.read<CollectionCubit<Review>>().add(
                  Review(id: word.id, due: book.now, firstSeen: book.now),
                );
                context.toast('Added to today\'s review');
              },
              child: const Text('Learn'),
            )
          else if (review.lapses > 0)
            Text('Forgotten ${review.lapses}x', style: context.text.bodySmall),
        ],
      ),
    );
  }
}

class _Related extends StatelessWidget {
  const _Related(this.title, this.terms, this.book);

  final String title;
  final List<String> terms;
  final WordBook book;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RuledHeader(title),
      const SizedBox(height: 4),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final term in terms)
            if (book.entryFor(term) case final entry?)
              ActionChip(
                label: Text(term),
                avatar: Icon(
                  Icons.arrow_outward_rounded,
                  color: context.colors.primary,
                ),
                onPressed: () => context.push<void>(WordPage(wordId: entry.id)),
              )
            else
              Chip(label: Text(term)),
        ],
      ),
    ],
  );
}
