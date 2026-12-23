import 'package:wordsmith/core/core.dart';

import '../../domain/quiz.dart';
import '../../domain/review.dart';
import '../../domain/word.dart';
import '../book_context.dart';
import '../widgets/editorial.dart';
import '../widgets/quiz_setup_sheet.dart';
import '../widgets/result_tile.dart';
import 'history_page.dart';
import 'review_page.dart';

class PracticePage extends StatelessWidget {
  const PracticePage({super.key});

  static const _icons = {
    QuizMode.meaning: Icons.menu_book_rounded,
    QuizMode.synonym: Icons.compare_arrows_rounded,
    QuizMode.gap: Icons.short_text_rounded,
    QuizMode.spelling: Icons.keyboard_alt_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final queue = studyQueue(
      book.words,
      book.reviews,
      book.now,
      newPerDay: context.settings.newPerDay,
    );
    final tricky = book.tricky;
    return Scaffold(
      appBar: AppBar(title: const Text('Practice')),
      body: CollectionView<Word>(
        empty: const EmptyState(
          icon: Icons.edit_note_rounded,
          title: 'No words to practise',
        ),
        builder: (context, words) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Material(
              color: context.colors.primary,
              borderRadius: BorderRadius.circular(6),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: queue.isEmpty
                    ? null
                    : () => context.push<void>(ReviewPage(words: queue)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              queue.isEmpty
                                  ? 'Reviews done'
                                  : '${queue.length} cards to review',
                              style: context.text.headlineSmall?.copyWith(
                                color: context.colors.onPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Words return just before you forget them',
                              style: context.text.bodyMedium?.copyWith(
                                color: context.colors.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        queue.isEmpty
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        color: context.colors.onPrimary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const RuledHeader('Quizzes'),
            for (final m in QuizMode.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(_icons[m], color: context.colors.primary),
                title: Text(m.label, style: context.text.titleLarge),
                subtitle: Text(m.description),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => QuizSetupSheet.show(
                  context,
                  pool: words,
                  source: 'Whole dictionary',
                  mode: m,
                ),
              ),
            if (tricky.isNotEmpty) ...[
              const SizedBox(height: 10),
              AppCard(
                onTap: () => QuizSetupSheet.show(
                  context,
                  pool: tricky,
                  source: 'Tricky words',
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${tricky.length} tricky words',
                            style: context.text.titleLarge,
                          ),
                          Text(
                            tricky.take(4).map((w) => w.term).join(', '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Drill',
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            RuledHeader(
              'Recent results',
              actionLabel: book.results.isEmpty ? null : 'See all',
              onAction: () => context.push<void>(const HistoryPage()),
            ),
            if (book.results.isEmpty)
              const Text('Your quiz scores will appear here.'),
            for (final r in book.results.take(3)) ResultTile(result: r),
          ],
        ),
      ),
    );
  }
}
