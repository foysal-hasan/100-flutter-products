import 'package:classmate/core/core.dart';

import '../../domain/course.dart';
import '../../domain/gpa.dart';
import '../../domain/gradebook.dart';
import '../planner_context.dart';
import '../widgets/grade_sheet.dart';

class GradebookPage extends StatefulWidget {
  const GradebookPage({super.key, required this.courseId});

  final String courseId;

  @override
  State<GradebookPage> createState() => _GradebookPageState();
}

class _GradebookPageState extends State<GradebookPage> {
  double _assumed = 85;

  void _edit(Course course, [GradeItem? item]) =>
      context.sheet<void>((_) => GradeSheet(course: course, item: item));

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final course = planner.course(widget.courseId);
    if (course == null) return Scaffold(appBar: AppBar());
    final book = planner.gradebook(course);
    final tone = context.courseTone(course.color);
    return Scaffold(
      appBar: AppBar(title: Text(course.name)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(course),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Mark'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          _Summary(book: book),
          const SizedBox(height: 12),
          if (book.openWeight > 0)
            _WhatIf(
              book: book,
              assumed: _assumed,
              onAssumed: (v) => setState(() => _assumed = v),
              onTarget: (v) => context.read<CollectionCubit<Course>>().update(
                course.copyWith(target: v),
              ),
            ),
          for (final w in course.weights) ...[
            Padding(
              padding: const EdgeInsets.only(top: 22, bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(w.name, style: context.text.titleMedium),
                  ),
                  Text(
                    switch (book.averageOf(w.name)) {
                      null => '${w.percent}% of grade, open',
                      final a =>
                        '${w.percent}% of grade, average ${a.toStringAsFixed(1)}%',
                    },
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (book.averageOf(w.name) == null)
              Text(
                'No marks yet.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (final item in book.items.where(
                      (i) => i.category == w.name,
                    ))
                      ListTile(
                        onTap: () => _edit(course, item),
                        title: Text(item.title),
                        subtitle: Text(
                          '${Fmt.date(item.date)} · ${_points(item.score)} of ${_points(item.outOf)}',
                        ),
                        trailing: Text(
                          '${item.percent.round()}%',
                          style: context.text.titleMedium?.copyWith(
                            color: tone,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  static String _points(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : '$v';
}

class _Summary extends StatelessWidget {
  const _Summary({required this.book});

  final Gradebook book;

  @override
  Widget build(BuildContext context) {
    final score = book.score;
    final tone = context.courseTone(book.course.color);
    final trend = book.trend;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current grade',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      score == null ? '--' : '${score.toStringAsFixed(1)}%',
                      style: context.text.displaySmall,
                    ),
                  ],
                ),
              ),
              if (score != null)
                Text(
                  gradeFor(score).letter,
                  style: context.text.displaySmall?.copyWith(color: tone),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${book.gradedWeight}% of the final grade is decided',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (trend.length > 2) ...[
            const SizedBox(height: 14),
            LineChart(
              values: trend,
              height: 72,
              color: tone,
              labels: [
                Fmt.dayMonth(book.items.last.date),
                Fmt.dayMonth(book.items.first.date),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _WhatIf extends StatelessWidget {
  const _WhatIf({
    required this.book,
    required this.assumed,
    required this.onAssumed,
    required this.onTarget,
  });

  final Gradebook book;
  final double assumed;
  final ValueChanged<double> onAssumed;
  final ValueChanged<int> onTarget;

  @override
  Widget build(BuildContext context) {
    final target = book.course.target;
    final needed = book.neededFor(target)!;
    final projected = book.projected(assumed);
    final (message, tone) = switch (needed) {
      <= 0 => ('Your target is already secured.', const Color(0xFF16A34A)),
      > 100 => (
        'Out of reach: you would need ${needed.toStringAsFixed(0)}% in the rest.',
        context.colors.error,
      ),
      _ => (
        'You need ${needed.toStringAsFixed(1)}% on average in the remaining ${book.openWeight}%.',
        context.colors.onSurface,
      ),
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Target', style: context.text.titleMedium)),
              IconButton(
                tooltip: 'Lower target',
                onPressed: target > 50 ? () => onTarget(target - 1) : null,
                icon: const Icon(Icons.remove_rounded, size: 18),
              ),
              Text('$target%', style: context.text.titleMedium),
              IconButton(
                tooltip: 'Raise target',
                onPressed: target < 100 ? () => onTarget(target + 1) : null,
                icon: const Icon(Icons.add_rounded, size: 18),
              ),
            ],
          ),
          Text(message, style: context.text.bodyMedium?.copyWith(color: tone)),
          const Divider(height: 28),
          Text('What if', style: context.text.titleMedium),
          Slider(
            value: assumed,
            max: 100,
            divisions: 100,
            label: '${assumed.round()}%',
            onChanged: onAssumed,
          ),
          Text(
            'With ${assumed.round()}% in the rest you finish at ${projected.toStringAsFixed(1)}%, ${gradeFor(projected).letter}.',
            style: context.text.bodyMedium,
          ),
        ],
      ),
    );
  }
}
