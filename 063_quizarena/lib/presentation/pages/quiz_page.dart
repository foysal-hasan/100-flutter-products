import 'package:flutter/services.dart';
import 'package:quizarena/core/core.dart';

import '../../domain/game_record.dart';
import '../../domain/quiz.dart';
import '../arena_context.dart';
import '../widgets/category_style.dart';
import '../widgets/game_tile.dart';
import 'quiz_editor_page.dart';

/// Overview of one quiz: play, share, edit, results.
class QuizPage extends StatelessWidget {
  const QuizPage({super.key, required this.quizId});

  final String quizId;

  Future<void> _share(BuildContext context, Quiz quiz) async {
    await Clipboard.setData(ClipboardData(text: QuizCode.encode(quiz)));
    if (context.mounted) {
      context.toast('Code copied. Send it to anyone with QuizArena.');
    }
  }

  void _delete(BuildContext context, Quiz quiz) {
    final quizzes = context.read<CollectionCubit<Quiz>>()..remove(quiz.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${quiz.title} deleted'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => quizzes.add(quiz),
          ),
        ),
      );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<CollectionCubit<Quiz>>().byId(quizId);
    if (quiz == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.quiz_rounded,
          title: 'This quiz was deleted',
        ),
      );
    }
    final isMine = quiz.author == context.userName;
    final games = context
        .watchAll<GameRecord>()
        .where((g) => g.refId == quiz.id)
        .toList();
    final best = games.fold(0, (b, g) => g.points > b ? g.points : b);
    final missing = minQuizQuestions - quiz.questions.length;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Copy quiz code',
            onPressed: quiz.isPlayable ? () => _share(context, quiz) : null,
            icon: const Icon(Icons.ios_share_rounded),
          ),
          if (isMine)
            IconButton(
              tooltip: 'Edit quiz',
              onPressed: () => context.push<void>(QuizEditorPage(quiz: quiz)),
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            tooltip: 'Delete quiz',
            onPressed: () => _delete(context, quiz),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            spacing: 16,
            children: [
              CategoryBadge(quiz.category, size: 76),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(quiz.title, style: context.text.headlineSmall),
                    const SizedBox(height: 4),
                    Text(
                      isMine
                          ? 'Created ${Fmt.date(quiz.createdAt)}'
                          : 'By ${quiz.author}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (quiz.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(quiz.description, style: context.text.bodyLarge),
          ],
          const SizedBox(height: 16),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Questions',
                  value: '${quiz.questions.length}',
                ),
              ),
              Expanded(
                child: StatTile(label: 'Played', value: '${games.length}'),
              ),
              Expanded(
                child: StatTile(
                  label: 'Best score',
                  value: best == 0 ? '-' : Fmt.number(best),
                ),
              ),
            ],
          ),
          if (games.isNotEmpty) ...[
            const SectionHeader('Results'),
            Card(
              child: Column(
                children: [
                  for (final game in games.take(5)) GameTile(game: game),
                ],
              ),
            ),
          ],
          const SectionHeader('Questions'),
          if (!isMine)
            AppCard(
              child: Row(
                spacing: 12,
                children: [
                  Icon(
                    Icons.visibility_off_outlined,
                    color: context.colors.onSurfaceVariant,
                  ),
                  const Expanded(
                    child: Text('Hidden, so you can play it fairly.'),
                  ),
                ],
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (final (i, q) in quiz.questions.indexed)
                    ListTile(
                      leading: Text(
                        '${i + 1}',
                        style: context.text.titleMedium,
                      ),
                      title: Text(q.text),
                      subtitle: Text(q.answerText),
                    ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: FilledButton(
          onPressed: quiz.isPlayable ? () => context.playQuiz(quiz) : null,
          child: Text(
            quiz.isPlayable
                ? 'Play quiz'
                : 'Add $missing more ${missing == 1 ? 'question' : 'questions'}',
          ),
        ),
      ),
    );
  }
}
