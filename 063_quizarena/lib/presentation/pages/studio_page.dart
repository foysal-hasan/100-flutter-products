import 'package:quizarena/core/core.dart';

import '../../domain/game_record.dart';
import '../../domain/quiz.dart';
import '../arena_context.dart';
import '../widgets/category_style.dart';
import '../widgets/top_actions.dart';
import 'import_quiz_sheet.dart';
import 'quiz_editor_page.dart';
import 'quiz_page.dart';

/// Quizzes written by the player and quizzes received from others.
class StudioPage extends StatelessWidget {
  const StudioPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Studio'), actions: const [TopActions()]),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: null,
      onPressed: () => context.push<void>(const QuizEditorPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New quiz'),
    ),
    body: CollectionView<Quiz>(
      builder: (context, quizzes) {
        final me = context.userName;
        final mine = quizzes.where((q) => q.author == me).toList();
        final received = quizzes.where((q) => q.author != me).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            AppCard(
              onTap: () =>
                  context.sheet<void>((_) => ImportQuizSheet(opener: context)),
              child: Row(
                spacing: 14,
                children: [
                  Icon(
                    Icons.qr_code_2_rounded,
                    size: 32,
                    color: context.colors.tertiary,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Got a quiz code?',
                          style: context.text.titleMedium,
                        ),
                        Text(
                          'Paste it to add the quiz',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SectionHeader('Your quizzes'),
            if (mine.isEmpty)
              Text(
                'Write a quiz for friends, class or the office. Three '
                'questions are enough.',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            for (final quiz in mine) _QuizTile(quiz: quiz),
            if (received.isNotEmpty) ...[
              const SectionHeader('From others'),
              for (final quiz in received) _QuizTile(quiz: quiz),
            ],
          ],
        );
      },
    ),
  );
}

class _QuizTile extends StatelessWidget {
  const _QuizTile({required this.quiz});

  final Quiz quiz;

  @override
  Widget build(BuildContext context) {
    final plays = context
        .watchAll<GameRecord>()
        .where((g) => g.refId == quiz.id)
        .length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(QuizPage(quizId: quiz.id)),
        child: Row(
          spacing: 14,
          children: [
            CategoryBadge(quiz.category, size: 52),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(quiz.title, style: context.text.titleMedium),
                  Text(
                    '${quiz.questions.length} questions, '
                    '${plays == 0
                        ? 'not played yet'
                        : plays == 1
                        ? 'played once'
                        : 'played $plays times'}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (!quiz.isPlayable)
              const Pill('Draft', color: Color(0xFFF97316))
            else
              const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
