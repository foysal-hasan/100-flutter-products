import 'package:flutter/services.dart';
import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/leave_request.dart';
import '../../domain/leave_rules.dart';
import '../../domain/notice.dart';
import '../../domain/report.dart';
import '../../domain/time_entry.dart';
import '../cubits/people_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/person_bits.dart';
import '../widgets/styles.dart';
import 'time_page.dart';

/// Figures for the people the user manages; HR sees everyone.
class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  void _export(BuildContext context, List<Employee> team, int year) {
    final csv = leaveCsv(
      team,
      context.read<CollectionCubit<LeaveRequest>>().items,
      context.read<CollectionCubit<PublicHoliday>>().items,
      year,
    );
    Clipboard.setData(ClipboardData(text: csv));
    context.toast('Leave balances copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final access = context.access;
    final team = context.employees
        .where((e) => access.canSeePrivate(e.id))
        .toList();
    final ids = {for (final e in team) e.id};
    final leave = context.leave
        .where((r) => ids.contains(r.employeeId))
        .toList();
    final holidays = context.holidays;
    final lastMonday = weekStart(now).subtract(const Duration(days: 7));
    final hours = [
      for (final e in team)
        (
          e,
          weekSummary(
            e,
            lastMonday.dateOnly,
            entries: context.timeEntries,
            requests: leave,
            holidays: holidays,
            now: now,
          ),
        ),
    ]..sort((a, b) => b.$2.difference.compareTo(a.$2.difference));
    final sick = daysPerMonth(leave, holidays, LeaveType.sick, now);
    final annual = daysPerMonth(leave, holidays, LeaveType.annual, now);
    final open = team.fold<double>(
      0,
      (sum, e) => sum + leaveBalance(e, leave, holidays, now.year).left,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Copy leave balances as CSV',
              onPressed: () => _export(context, team, now.year),
              icon: const Icon(Icons.file_download_outlined),
            ),
          ),
        ],
      ),
      body: CollectionView<Employee>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          children: [
            Muted(switch (access) {
              _ when access.isHr => 'Everyone at the company',
              _ when access.canManage => 'You and your team',
              _ => 'Only you',
            }),
            const SizedBox(height: 12),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: StatTile(label: 'People', value: '${team.length}'),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Unused leave',
                    value: formatDays(open),
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Sick days',
                    value: formatDays(sick.fold(0, (s, m) => s + m.$2)),
                  ),
                ),
              ],
            ),
            if (access.isHr) ...[
              const SectionHeader('People by department'),
              AppCard(child: _Headcount(team)),
              const SectionHeader('Away today'),
              AppCard(
                child: Column(
                  spacing: 14,
                  children: [
                    for (final MapEntry(:key, :value) in absenceByDepartment(
                      team,
                      leave,
                      now,
                    ).entries)
                      ShareRow(
                        label: key,
                        value: Fmt.percent(value),
                        share: value,
                        color: departmentColor(key),
                      ),
                  ],
                ),
              ),
            ],
            const SectionHeader('Annual leave per month'),
            AppCard(
              child: BarChart(
                format: (d) => d == 0 ? '' : d.toStringAsFixed(0),
                points: [
                  for (final (month, days) in annual)
                    ChartPoint(Fmt.pattern('MMM', month), days),
                ],
              ),
            ),
            const SectionHeader('Hours last week'),
            RowGroup(
              children: [
                for (final (e, summary) in hours) _HoursRow(e, summary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HoursRow extends StatelessWidget {
  const _HoursRow(this.employee, this.summary);

  final Employee employee;
  final WeekSummary summary;

  @override
  Widget build(BuildContext context) {
    final over = !summary.difference.isNegative;
    return InfoTile(
      leading: PresenceAvatar(employee, size: 38),
      title: employee.name,
      subtitle:
          '${formatHours(summary.total)} of ${formatHours(summary.target)}',
      trailing: Text(
        formatHours(summary.difference, signed: true),
        style: context.text.titleSmall?.copyWith(
          color: over ? const Color(0xFF059669) : const Color(0xFFD97706),
        ),
      ),
      onTap: () => context.push<void>(TimesheetPage(employeeId: employee.id)),
    );
  }
}

class _Headcount extends StatelessWidget {
  const _Headcount(this.team);

  final List<Employee> team;

  @override
  Widget build(BuildContext context) {
    final counts = {
      for (final d in departments)
        d: team.where((e) => e.department == d).length,
    };
    return Row(
      spacing: 20,
      children: [
        DonutChart(
          size: 124,
          thickness: 16,
          points: [
            for (final MapEntry(:key, :value) in counts.entries)
              ChartPoint(key, value.toDouble(), color: departmentColor(key)),
          ],
          center: Text('${team.length}', style: context.text.headlineSmall),
        ),
        Expanded(
          child: Column(
            spacing: 8,
            children: [
              for (final MapEntry(:key, :value) in counts.entries)
                Row(
                  children: [
                    Expanded(child: Legend(key, departmentColor(key))),
                    Text('$value', style: context.text.labelLarge),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
