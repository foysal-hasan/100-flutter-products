import 'package:wordsmith/core/core.dart';

import '../../domain/quiz.dart';
import '../../domain/word.dart';
import '../book_context.dart';
import '../pages/quiz_page.dart';
import 'editorial.dart';
import 'word_tile.dart';

class ResultTile extends StatelessWidget {
  const ResultTile({super.key, required this.result});

  final QuizResult result;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.sheet<void>((_) => _ResultSheet(result: result)),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.colors.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.source, style: context.text.titleMedium),
                Text(
                  '${result.mode.label}, ${Fmt.ago(result.at)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${result.score}/${result.total}',
            style: context.text.titleLarge?.copyWith(
              color: result.missedIds.isEmpty ? context.colors.primary : null,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ResultSheet extends StatelessWidget {
  const _ResultSheet({required this.result});

  final QuizResult result;

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final missed = result.missedIds.map(book.word).nonNulls.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Kicker('${result.mode.label}, ${Fmt.date(result.at)}'),
        const SizedBox(height: 4),
        Text(
          '${result.score} of ${result.total} correct',
          style: context.text.headlineMedium,
        ),
        const SizedBox(height: 12),
        if (missed.isEmpty)
          Text('No mistakes in this one.', style: context.text.bodyLarge)
        else ...[
          for (final Word w in missed) WordTile(word: w),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => QuizPage.start(
              context,
              pool: missed,
              source: result.source,
              mode: result.mode,
              replace: true,
            ),
            child: const Text('Practise the missed words'),
          ),
        ],
      ],
    );
  }
}
