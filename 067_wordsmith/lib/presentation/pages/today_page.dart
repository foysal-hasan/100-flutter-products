import 'package:wordsmith/core/core.dart';

import '../../domain/progress.dart';
import '../../domain/review.dart';
import '../../domain/word.dart';
import '../../domain/word_book.dart';
import '../book_context.dart';
import '../widgets/editorial.dart';
import '../widgets/save_sheet.dart';
import '../widgets/sentence_sheet.dart';
import '../widgets/word_tile.dart';
import 'archive_page.dart';
import 'reader_settings_page.dart';
import 'review_page.dart';
import 'word_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    return Scaffold(
      body: SafeArea(
        child: CollectionView<Word>(
          empty: const EmptyState(
            icon: Icons.menu_book_outlined,
            title: 'The dictionary is empty',
          ),
          builder: (context, words) {
            final word = wordOfTheDay(words, book.now);
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _Masthead(streak: currentStreak(book.days, book.now)),
                const SizedBox(height: 22),
                _WordOfTheDay(word: word),
                const SizedBox(height: 28),
                _SessionCard(book: book),
                _WritingPrompt(book: book, word: word),
                RuledHeader(
                  'Earlier this week',
                  actionLabel: 'Archive',
                  onAction: () => context.push<void>(const ArchivePage()),
                ),
                for (var i = 1; i <= 4; i++)
                  WordTile(
                    word: wordOfTheDay(
                      words,
                      DateTime(book.now.year, book.now.month, book.now.day - i),
                    ),
                    kicker: Fmt.pattern(
                      'EEEE',
                      DateTime(book.now.year, book.now.month, book.now.day - i),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Masthead extends StatelessWidget {
  const _Masthead({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: Text('Wordsmith', style: context.text.headlineMedium),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const ReaderSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      Divider(thickness: 2, color: context.colors.onSurface),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Expanded(
              child: Text(
                Fmt.pattern('EEEE, d MMMM', DateTime.now()),
                style: context.text.labelMedium,
              ),
            ),
            if (streak > 0)
              Text(
                '$streak-day streak',
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.primary,
                ),
              ),
          ],
        ),
      ),
      Divider(color: context.colors.onSurface),
    ],
  );
}

class _WordOfTheDay extends StatelessWidget {
  const _WordOfTheDay({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Kicker('Word of the day'),
      const SizedBox(height: 6),
      InkWell(
        onTap: () => context.push<void>(WordPage(wordId: word.id)),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(word.term, style: context.text.displayLarge),
        ),
      ),
      Text(
        context.settings.showPhonetic
            ? '${word.phonetic}, ${word.partOfSpeech}'
            : word.partOfSpeech,
        style: context.text.bodyLarge?.copyWith(
          fontStyle: FontStyle.italic,
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 16),
      Text(word.definition, style: context.text.headlineSmall),
      const SizedBox(height: 16),
      PullQuote(word.example, highlight: findUse(word.example, word.term)),
      const SizedBox(height: 20),
      Row(
        spacing: 12,
        children: [
          FilledButton(
            onPressed: () => context.push<void>(WordPage(wordId: word.id)),
            child: const Text('Full entry'),
          ),
          OutlinedButton.icon(
            onPressed: () => SaveSheet.show(context, word),
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Save'),
          ),
        ],
      ),
    ],
  );
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.book});

  final WordBook book;

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    final queue = studyQueue(
      book.words,
      book.reviews,
      book.now,
      newPerDay: settings.newPerDay,
    );
    final due = queue.where((w) => book.reviews.containsKey(w.id)).length;
    final fresh = queue.length - due;
    final answers = book.answersToday;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      queue.isEmpty ? 'All caught up' : 'Today\'s review',
                      style: context.text.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      queue.isEmpty
                          ? 'The next words come back tomorrow.'
                          : [
                              if (due > 0) '$due due',
                              if (fresh > 0) '$fresh new',
                            ].join(' and '),
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              ProgressRing(
                value: answers / settings.dailyGoal,
                size: 58,
                thickness: 6,
                child: Text('$answers', style: context.text.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: queue.isEmpty
                ? null
                : () => context.push<void>(ReviewPage(words: queue)),
            child: Text(
              queue.isEmpty ? 'Nothing due' : 'Review ${queue.length} words',
            ),
          ),
          const SizedBox(height: 10),
          Text(
            answers >= settings.dailyGoal
                ? 'Daily goal of ${settings.dailyGoal} answers reached'
                : '$answers of ${settings.dailyGoal} answers today',
            textAlign: TextAlign.center,
            style: context.text.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _WritingPrompt extends StatelessWidget {
  const _WritingPrompt({required this.book, required this.word});

  final WordBook book;
  final Word word;

  @override
  Widget build(BuildContext context) {
    final written = book.sentences
        .where((s) => s.wordId == word.id && s.at.isSameDay(book.now))
        .firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: AppCard(
        padding: const EdgeInsets.all(18),
        onTap: () => SentenceSheet.show(context, word, written),
        child: Row(
          children: [
            Icon(
              written == null ? Icons.edit_outlined : Icons.check_rounded,
              color: context.colors.primary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    written == null ? 'Use it in a sentence' : 'You wrote',
                    style: context.text.titleSmall,
                  ),
                  Text(
                    written?.text ??
                        'Words you write with are the ones you keep.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
