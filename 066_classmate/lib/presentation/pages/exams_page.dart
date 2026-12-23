import 'package:classmate/core/core.dart';

import '../../domain/exam.dart';
import '../planner_context.dart';
import '../widgets/exam_tile.dart';
import 'exam_form_page.dart';

class ExamsPage extends StatefulWidget {
  const ExamsPage({super.key});

  @override
  State<ExamsPage> createState() => _ExamsPageState();
}

class _ExamsPageState extends State<ExamsPage> {
  bool _past = false;

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final past = planner.exams.where((e) => e.isPast(planner.now)).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
    final shown = _past ? past : planner.upcomingExams;
    return Scaffold(
      appBar: AppBar(title: const Text('Exams')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push<void>(const ExamFormPage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Exam'),
      ),
      body: CollectionView<Exam>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text('Upcoming ${planner.upcomingExams.length}'),
                ),
                ButtonSegment(value: true, label: Text('Past ${past.length}')),
              ],
              selected: {_past},
              onSelectionChanged: (s) => setState(() => _past = s.first),
            ),
            const SizedBox(height: 16),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.quiz_outlined,
                title: _past ? 'No past exams' : 'No upcoming exams',
                message: _past
                    ? 'Exams move here when they end.'
                    : 'Add an exam to plan your revision.',
              ),
            for (final e in shown)
              ExamTile(exam: e, course: planner.course(e.courseId)),
          ],
        ),
      ),
    );
  }
}
