import 'package:quizarena/core/core.dart';

import '../../domain/question.dart';
import '../arena_context.dart';
import '../widgets/answer_review.dart';

/// Questions bookmarked for another look.
class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final questions = <Question>[
      for (final id in context.watchPlayer.savedIds) ?context.findQuestion(id),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Saved questions')),
      body: questions.isEmpty
          ? const EmptyState(
              icon: Icons.bookmark_outline_rounded,
              title: 'Nothing saved',
              message: 'Tap the bookmark next to any answer after a game.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: questions.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => QuestionCard(question: questions[i]),
            ),
      bottomNavigationBar: questions.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: FilledButton(
                onPressed: () => context.playQuestions('Saved', questions),
                child: const Text('Practise saved questions'),
              ),
            ),
    );
  }
}
