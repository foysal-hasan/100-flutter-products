import 'package:courseway/core/core.dart';

import '../../domain/course.dart';
import '../../domain/enrolment.dart';
import 'certificate_page.dart';

class QuizResultPage extends StatelessWidget {
  const QuizResultPage({
    super.key,
    required this.course,
    required this.answers,
    required this.score,
  });

  final Course course;
  final Map<int, int> answers;
  final double score;

  @override
  Widget build(BuildContext context) {
    final passed = score >= passMark;
    final right = (score * course.quiz.length).round();
    return Scaffold(
      appBar: AppBar(title: const Text('Your result')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            spacing: 20,
            children: [
              ProgressRing(
                value: score,
                size: 116,
                thickness: 12,
                color: passed ? null : context.colors.tertiary,
                child: Text(
                  Fmt.percent(score),
                  style: context.text.headlineSmall,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      passed ? 'Passed' : 'Not yet',
                      style: context.text.headlineSmall,
                    ),
                    Text(
                      passed
                          ? '$right of ${course.quiz.length} right. Your '
                                'certificate is ready.'
                          : '$right of ${course.quiz.length} right. '
                                '${Fmt.percent(passMark)} are needed.',
                      style: context.text.bodyLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SectionHeader('Answers'),
          for (final (i, item) in course.quiz.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AnswerCard(item: item, given: answers[i]),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: () => passed
              ? Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => CertificatePage(courseId: course.id),
                  ),
                )
              : context.pop<void>(),
          child: Text(passed ? 'View certificate' : 'Back to course'),
        ),
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.item, required this.given});

  final QuizItem item;
  final int? given;

  @override
  Widget build(BuildContext context) {
    final isRight = given == item.answer;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Icon(
            isRight ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: isRight ? context.colors.primary : context.colors.error,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(item.question, style: context.text.titleSmall),
                Text(
                  item.options[item.answer],
                  style: context.text.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!isRight && given != null)
                  Text('You chose: ${item.options[given!]}'),
                Text(
                  item.why,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
