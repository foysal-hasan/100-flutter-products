import 'package:wordsmith/core/core.dart';

import '../../domain/progress.dart';
import '../../domain/review.dart';
import '../../domain/word.dart';
import '../../domain/word_book.dart';
import '../book_context.dart';
import '../widgets/editorial.dart';
import '../widgets/heatmap.dart';
import '../widgets/word_tile.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final rate = accuracy(book.days, book.now);
    final next = forecast(book.reviews.values, book.now);
    final known =
        book.countOf(Strength.familiar) + book.countOf(Strength.mastered);
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: CollectionView<Word>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Text('$known words', style: context.text.displayMedium),
            Text(
              'you know well, out of ${book.words.length}',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            _StrengthBar(book: book),
            const RuledHeader('Practice days'),
            const SizedBox(height: 8),
            Heatmap(
              now: book.now,
              answers: {for (final d in book.days) d.id: d.answers},
              goal: context.settings.dailyGoal,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                for (final (value, label) in [
                  ('${currentStreak(book.days, book.now)}', 'day streak'),
                  ('${longestStreak(book.days)}', 'longest'),
                  (rate == null ? '--' : Fmt.percent(rate), 'recall, 30 days'),
                ])
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(value, style: context.text.headlineMedium),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const RuledHeader('Reviews coming up'),
            const SizedBox(height: 10),
            BarChart(
              height: 130,
              highlight: 0,
              format: (v) => '${v.round()}',
              points: [
                for (final (i, n) in next.indexed)
                  ChartPoint(
                    i == 0
                        ? 'Now'
                        : Fmt.pattern(
                            'E',
                            DateTime(
                              book.now.year,
                              book.now.month,
                              book.now.day + i,
                            ),
                          ),
                    n.toDouble(),
                  ),
              ],
            ),
            if (book.tricky.isNotEmpty) ...[
              const RuledHeader('Needs work'),
              for (final w in book.tricky.take(5)) WordTile(word: w),
            ],
          ],
        ),
      ),
    );
  }
}

class _StrengthBar extends StatelessWidget {
  const _StrengthBar({required this.book});

  final WordBook book;

  @override
  Widget build(BuildContext context) {
    Color tone(Strength s) => switch (s) {
      Strength.mastered => context.colors.primary,
      Strength.familiar => context.colors.primary.withValues(alpha: 0.62),
      Strength.learning => context.colors.primary.withValues(alpha: 0.32),
      Strength.fresh => context.colors.onSurface.withValues(alpha: 0.12),
    };
    final order = Strength.values.reversed.toList();
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 16,
            child: Row(
              spacing: 2,
              children: [
                for (final s in order)
                  if (book.countOf(s) case final n when n > 0)
                    Expanded(
                      flex: n,
                      child: ColoredBox(
                        color: tone(s),
                        child: const SizedBox.expand(),
                      ),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final s in order)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: 5,
                      children: [
                        Container(width: 9, height: 9, color: tone(s)),
                        Text(
                          '${book.countOf(s)}',
                          style: context.text.titleMedium,
                        ),
                      ],
                    ),
                    Text(s.label, style: context.text.bodySmall),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
