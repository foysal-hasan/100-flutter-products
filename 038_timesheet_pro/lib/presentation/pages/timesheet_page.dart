import 'package:timesheet_pro/core/core.dart';

import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../../domain/week.dart';
import '../widgets/week_grid.dart';
import '../work_context.dart';

/// Weekly grid of hours per project and day, handed in week by week.
class TimesheetPage extends StatefulWidget {
  const TimesheetPage({super.key});

  @override
  State<TimesheetPage> createState() => _TimesheetPageState();
}

class _TimesheetPageState extends State<TimesheetPage> {
  int _offset = 0;

  Future<void> _submit(DateTime start, List<TimeEntry> entries) async {
    final clashes = [
      for (final (i, a) in entries.indexed)
        if (entries.skip(i + 1).any(a.overlaps)) a,
    ].length;
    final cubit = context.read<CollectionCubit<WeekSubmission>>();
    final confirmed = await context.confirm(
      title: 'Submit ${formatHours(totalTime(entries))}?',
      message: clashes == 0
          ? 'Entries of this week are locked until you reopen it.'
          : 'This week has $clashes overlapping '
                '${clashes == 1 ? 'entry' : 'entries'}. Entries are locked '
                'until you reopen it.',
      action: 'Submit',
    );
    if (confirmed) {
      await cubit.add(
        WeekSubmission(id: weekId(start), submittedAt: DateTime.now()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final start = addDays(
      weekStart(DateTime.now(), firstDay: prefs.weekStart),
      _offset * 7,
    );
    final submissions = context.all<WeekSubmission>();
    final submission = submissions
        .where((s) => isSubmitted(start, [s]))
        .firstOrNull;
    final entries = entriesInWeek(context.all<TimeEntry>(), start);
    final rows = weekGrid(
      entries,
      start,
      pinned: [
        for (final p in context.all<Project>())
          if (!p.archived) p.id,
      ],
    );
    final total = totalTime(entries);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${Fmt.dayMonth(start)} – ${Fmt.dayMonth(addDays(start, 6))}',
        ),
        actions: [
          IconButton(
            tooltip: 'Previous week',
            onPressed: () => setState(() => _offset--),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: 'This week',
            onPressed: _offset == 0 ? null : () => setState(() => _offset = 0),
            icon: const Icon(Icons.today_rounded),
          ),
          IconButton(
            tooltip: 'Next week',
            onPressed: _offset == 0 ? null : () => setState(() => _offset++),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      body: CollectionView<TimeEntry>(
        builder: (context, _) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  _Summary(
                    total: total,
                    target: prefs.weeklyTarget,
                    submission: submission,
                  ),
                  const SizedBox(height: 14),
                  WeekHeader(start: start, entries: entries),
                  const SizedBox(height: 8),
                  for (final row in rows)
                    WeekGridRow(
                      row: row,
                      start: start,
                      locked: submission != null,
                    ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: submission == null
                    ? FilledButton.icon(
                        onPressed: entries.isEmpty
                            ? null
                            : () => _submit(start, entries),
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Submit week'),
                      )
                    : OutlinedButton.icon(
                        onPressed: () => context
                            .read<CollectionCubit<WeekSubmission>>()
                            .remove(submission.id),
                        icon: const Icon(Icons.lock_open_rounded, size: 18),
                        label: const Text('Reopen week'),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.total,
    required this.target,
    required this.submission,
  });

  final Duration total;
  final int target;
  final WeekSubmission? submission;

  @override
  Widget build(BuildContext context) {
    final difference = total - Duration(hours: target);
    return AppCard(
      child: Row(
        children: [
          ProgressRing(
            value: total.inMinutes / (target * 60),
            size: 64,
            thickness: 7,
            child: Text(
              Fmt.percent(total.inMinutes / (target * 60)),
              style: context.text.labelMedium,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatHours(total), style: context.text.headlineSmall),
                Text(
                  difference.isNegative
                      ? '${formatHours(-difference)} below target'
                      : '${formatHours(difference)} above target',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (submission != null)
            Pill(
              'Submitted ${Fmt.dayMonth(submission!.submittedAt)}',
              icon: Icons.lock_rounded,
            )
          else
            Pill('Open', color: context.colors.onSurfaceVariant),
        ],
      ),
    );
  }
}
