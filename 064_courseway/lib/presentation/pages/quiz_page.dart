import 'package:courseway/core/core.dart';

import '../../domain/enrolment.dart';
import '../learn_context.dart';
import '../widgets/check_card.dart';
import 'quiz_result_page.dart';

/// Final quiz. All questions are graded together.
class QuizPage extends StatefulWidget {
  const QuizPage({super.key, required this.courseId});

  final String courseId;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final Map<int, int> _answers = {};

  void _submit() {
    final course = context.course(widget.courseId)!;
    final score = gradeQuiz(course.quiz, _answers);
    context.changeEnrolment(
      widget.courseId,
      (e) => e.submitQuiz(score, DateTime.now()),
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => QuizResultPage(
          course: course,
          answers: {..._answers},
          score: score,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final course = context.course(widget.courseId);
    final enrolment = context.watchEnrolment(widget.courseId);
    final left = enrolment?.attemptsLeft(DateTime.now()) ?? 0;
    if (course == null || enrolment == null || left <= 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Final quiz')),
        body: EmptyState(
          icon: Icons.hourglass_empty_rounded,
          title: 'No attempts left today',
          message:
              'You can try $attemptsPerDay times a day. Use the time to reread '
              'the lessons.',
          actionLabel: 'Back to course',
          onAction: () => context.pop<void>(),
        ),
      );
    }
    final open = course.quiz.length - _answers.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Final quiz'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: _answers.length / course.quiz.length,
            minHeight: 4,
            backgroundColor: context.colors.outlineVariant,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text(
            '${Fmt.percent(passMark)} right answers earn the certificate. '
            '$left of $attemptsPerDay attempts left today.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          for (final (q, item) in course.quiz.indexed) ...[
            SectionHeader('${q + 1}. ${item.question}'),
            for (final (i, option) in item.options.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ChoiceRow(
                  label: option,
                  isPicked: _answers[q] == i,
                  onTap: () => setState(() => _answers[q] = i),
                ),
              ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: open == 0 ? _submit : null,
          child: Text(
            open == 0
                ? 'Submit answers'
                : '$open ${open == 1 ? 'question' : 'questions'} to go',
          ),
        ),
      ),
    );
  }
}
