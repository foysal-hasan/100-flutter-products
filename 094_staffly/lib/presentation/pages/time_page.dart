import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/time_entry.dart';
import '../cubits/people_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/clock_card.dart';
import '../widgets/week_card.dart';
import 'time_form_page.dart';

/// The user's own clock and timesheet.
class TimePage extends StatelessWidget {
  const TimePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Time')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_time',
      onPressed: () => context.push<void>(const TimeFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Entry'),
    ),
    body: CollectionView<TimeEntry>(
      builder: (context, _) => const Timesheet(
        employeeId: currentEmployeeId,
        header: Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: ClockCard(),
        ),
      ),
    ),
  );
}

/// Timesheet of someone else, for their managers.
class TimesheetPage extends StatelessWidget {
  const TimesheetPage({super.key, required this.employeeId});

  final String employeeId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.employee(employeeId)?.name ?? 'Timesheet'),
    ),
    body: Timesheet(employeeId: employeeId),
  );
}

class Timesheet extends StatefulWidget {
  const Timesheet({super.key, required this.employeeId, this.header});

  final String employeeId;
  final Widget? header;

  @override
  State<Timesheet> createState() => _TimesheetState();
}

class _TimesheetState extends State<Timesheet> {
  late var _monday = weekStart(DateTime.now());

  void _shift(int weeks) => setState(
    () => _monday = DateTime(
      _monday.year,
      _monday.month,
      _monday.day + 7 * weeks,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final employee = context.employee(widget.employeeId);
    if (employee == null) return const SizedBox.shrink();
    final entries = context.timeEntries;
    final summary = weekSummary(
      employee,
      _monday,
      entries: entries,
      requests: context.leave,
      holidays: context.holidays,
      now: now,
    );
    final sunday = DateTime(_monday.year, _monday.month, _monday.day + 6);
    final week =
        entries
            .where(
              (e) =>
                  e.employeeId == employee.id &&
                  !e.start.isBefore(_monday) &&
                  e.start.isBefore(sunday.add(const Duration(days: 1))),
            )
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    final locked = isLocked(_monday, now);
    final isCurrent = _monday == weekStart(now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      children: [
        ?widget.header,
        Row(
          children: [
            IconButton(
              tooltip: 'Previous week',
              onPressed: () => _shift(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                isCurrent
                    ? 'This week'
                    : '${Fmt.dayMonth(_monday)} – ${Fmt.dayMonth(sunday)}',
                textAlign: TextAlign.center,
                style: context.text.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Next week',
              onPressed: isCurrent ? null : () => _shift(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        WeekCard(summary: summary, monday: _monday, isCurrent: isCurrent),
        if (locked) ...[
          const SizedBox(height: 12),
          const Callout(
            'This week is closed. Only a manager can correct it.',
            icon: Icons.lock_outline_rounded,
            color: Color(0xFF64748B),
          ),
        ],
        const SectionHeader('Entries'),
        if (week.isEmpty)
          const AppCard(child: Text('No time recorded this week.'))
        else
          RowGroup(
            children: [
              for (final e in week)
                TimeTile(
                  e,
                  onTap: _canEdit(context, locked)
                      ? () => context.push<void>(TimeFormPage(entry: e))
                      : null,
                ),
            ],
          ),
      ],
    );
  }

  bool _canEdit(BuildContext context, bool locked) {
    final access = context.access;
    if (access.canDecide(widget.employeeId) || access.isHr) return true;
    return widget.employeeId == currentEmployeeId && !locked;
  }
}
