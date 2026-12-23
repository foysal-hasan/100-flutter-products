import 'package:timesheet_pro/core/core.dart';

import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../../domain/week.dart';
import '../work_context.dart';
import 'day_sheet.dart';

/// Widths shared by the header and the rows.
const _totalWidth = 52.0;

/// Day names, dates and daily totals.
class WeekHeader extends StatelessWidget {
  const WeekHeader({super.key, required this.start, required this.entries});

  final DateTime start;
  final List<TimeEntry> entries;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < 7; i++)
        Expanded(
          child: _HeaderCell(
            day: addDays(start, i),
            total: totalTime(entriesOn(addDays(start, i), entries)),
          ),
        ),
      SizedBox(
        width: _totalWidth,
        child: Text(
          'Total',
          textAlign: TextAlign.end,
          style: context.text.labelSmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
    ],
  );
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({required this.day, required this.total});

  final DateTime day;
  final Duration total;

  @override
  Widget build(BuildContext context) {
    final isToday = day.isSameDay(DateTime.now());
    return Column(
      children: [
        Text(
          Fmt.pattern('EEE', day),
          maxLines: 1,
          style: context.text.labelSmall?.copyWith(
            letterSpacing: 0,
            color: isToday
                ? context.colors.primary
                : context.colors.onSurfaceVariant,
          ),
        ),
        Text(
          '${day.day}',
          style: context.text.titleSmall?.copyWith(
            color: isToday ? context.colors.primary : null,
          ),
        ),
        Text(
          total == Duration.zero ? ' ' : _short(total),
          maxLines: 1,
          style: context.text.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

/// `2:35`
String _short(Duration d) =>
    '${d.inHours}:${(d.inMinutes % 60).toString().padLeft(2, '0')}';

/// One project with a tappable cell per day.
class WeekGridRow extends StatelessWidget {
  const WeekGridRow({
    super.key,
    required this.row,
    required this.start,
    required this.locked,
  });

  final WeekRow row;
  final DateTime start;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final project = context.find<Project>(row.projectId);
    final color = Color(project?.color ?? 0xFF64748B);
    final today = DateTime.now().dateOnly;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            project?.name ?? 'Removed project',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
          Row(
            children: [
              for (final (i, time) in row.days.indexed)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Material(
                      color: time == Duration.zero
                          ? context.colors.surfaceContainerLow
                          : color.withValues(alpha: 0.16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                        side: BorderSide(
                          color: time == Duration.zero
                              ? context.colors.outlineVariant
                              : Colors.transparent,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: addDays(start, i).isAfter(today)
                            ? null
                            : () => showDaySheet(
                                context,
                                day: addDays(start, i),
                                projectId: row.projectId,
                                locked: locked,
                              ),
                        child: SizedBox(
                          height: 40,
                          child: Center(
                            child: Text(
                              time == Duration.zero ? '·' : _short(time),
                              style: context.text.labelMedium?.copyWith(
                                letterSpacing: 0,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              SizedBox(
                width: _totalWidth - 4,
                child: Text(
                  _short(row.total),
                  textAlign: TextAlign.end,
                  style: context.text.titleSmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
