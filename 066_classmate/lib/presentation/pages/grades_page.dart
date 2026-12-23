import 'package:classmate/core/core.dart';

import '../../domain/course.dart';
import '../../domain/gpa.dart';
import '../../domain/planner.dart';
import '../cubits/settings_cubit.dart';
import '../planner_context.dart';
import 'gradebook_page.dart';
import 'terms_page.dart';

class GradesPage extends StatelessWidget {
  const GradesPage({super.key});

  static String _advice(double? needed) => switch (needed) {
    null => 'Every course has marks. Raise the open ones to move your GPA.',
    <= 0 => 'Your ungraded courses can no longer push you below it.',
    > 4 => 'Out of reach this term, even with straight As in open courses.',
    _ =>
      'Average ${needed.toStringAsFixed(2)} grade points in courses without marks.',
  };

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final settings = context.settings;
    final results = planner.resultsIn(planner.term?.id);
    final gpa = planner.term == null ? null : planner.gpaIn(planner.term!);
    final overall = planner.overallGpa;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grades'),
        actions: [
          IconButton(
            tooltip: 'Terms',
            onPressed: () => context.push<void>(const TermsPage()),
            icon: const Icon(Icons.history_edu_outlined),
          ),
        ],
      ),
      body: CollectionView<Course>(
        empty: const EmptyState(
          icon: Icons.school_outlined,
          title: 'No courses yet',
          message: 'Add courses in the timetable to track their grades.',
        ),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  ProgressRing(
                    value: (gpa ?? 0) / 4,
                    size: 124,
                    thickness: 13,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          gpa?.toStringAsFixed(2) ?? '--',
                          style: context.text.headlineMedium,
                        ),
                        Text('term GPA', style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Line(
                          'Overall GPA',
                          overall?.toStringAsFixed(2) ?? '--',
                        ),
                        const Divider(height: 20),
                        _Line(
                          'Term credits',
                          '${planner.courses.fold(0, (s, c) => s + c.credits)}',
                        ),
                        const Divider(height: 20),
                        _Line(
                          'Graded',
                          '${results.where((r) => r.score != null).length} of ${results.length}',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _TargetCard(
              target: settings.targetGpa,
              advice: _advice(pointsNeeded(results, settings.targetGpa)),
              onChanged: (v) => context.read<PlannerSettingsCubit>().save(
                settings.copyWith(targetGpa: v),
              ),
            ),
            SectionHeader(planner.term?.name ?? 'Courses'),
            for (final c in planner.courses)
              _CourseGrade(course: c, planner: planner),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
      Text(value, style: context.text.titleMedium),
    ],
  );
}

class _TargetCard extends StatelessWidget {
  const _TargetCard({
    required this.target,
    required this.advice,
    required this.onChanged,
  });

  final double target;
  final String advice;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Target GPA ${target.toStringAsFixed(1)}',
          style: context.text.titleMedium,
        ),
        Slider(
          value: target,
          min: 1,
          max: 4,
          divisions: 30,
          label: target.toStringAsFixed(1),
          onChanged: onChanged,
        ),
        Text(
          advice,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class _CourseGrade extends StatelessWidget {
  const _CourseGrade({required this.course, required this.planner});

  final Course course;
  final Planner planner;

  @override
  Widget build(BuildContext context) {
    final book = planner.gradebook(course);
    final score = book.score;
    final tone = context.courseTone(course.color);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(GradebookPage(courseId: course.id)),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                score == null ? '--' : gradeFor(score).letter,
                style: context.text.titleMedium?.copyWith(color: tone),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: book.gradedWeight / 100,
                      minHeight: 5,
                      color: tone,
                      backgroundColor: tone.withValues(alpha: 0.14),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${course.credits} credits, ${book.gradedWeight}% decided',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Text(
              score == null ? 'Add' : '${score.toStringAsFixed(1)}%',
              style: context.text.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
