import 'package:flutter/services.dart';
import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/onboarding.dart';
import '../cubits/people_desk.dart';
import '../widgets/balance_card.dart';
import '../widgets/blocks.dart';
import '../widgets/employee_documents.dart';
import '../widgets/leave_tile.dart';
import '../widgets/person_bits.dart';
import '../widgets/styles.dart';
import '../widgets/tone_pill.dart';
import 'employee_form_page.dart';
import 'onboarding_page.dart';
import 'time_page.dart';

class EmployeePage extends StatelessWidget {
  const EmployeePage({super.key, required this.employeeId});

  final String employeeId;

  Future<void> _remove(BuildContext context, Employee employee) async {
    final desk = PeopleDesk.of(context);
    final reports = context
        .read<CollectionCubit<Employee>>()
        .items
        .where((e) => e.managerId == employeeId)
        .length;
    final confirmed = await context.confirm(
      title: 'Remove ${employee.name}?',
      message: reports == 0
          ? 'Leave and time records stay in the history.'
          : '${plural(reports, 'direct report')} will move to the next manager.',
      action: 'Remove',
    );
    if (!confirmed || !context.mounted) return;
    desk.removeEmployee(employee);
    context
      ..pop<void>()
      ..toast('${employee.name} removed');
  }

  @override
  Widget build(BuildContext context) {
    final employee = context.employee(employeeId);
    if (employee == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'No longer at the company',
        ),
      );
    }
    final now = DateTime.now();
    final access = context.access;
    final isMe = employeeId == currentEmployeeId;
    final private = access.canSeePrivate(employeeId);
    final manager = context.employee(employee.managerId ?? '');
    final reports = context.employees
        .where((e) => e.managerId == employeeId)
        .toList();
    final leave =
        context.leave.where((r) => r.employeeId == employeeId).toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    final onboarding = context
        .watch<CollectionCubit<Onboarding>>()
        .items
        .where((o) => o.employeeId == employeeId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (access.isHr || isMe)
            IconButton(
              tooltip: 'Edit profile',
              onPressed: () =>
                  context.push<void>(EmployeeFormPage(employee: employee)),
              icon: const Icon(Icons.edit_outlined),
            ),
          if (access.isHr && !isMe)
            IconButton(
              tooltip: 'Remove employee',
              onPressed: () => _remove(context, employee),
              icon: const Icon(Icons.person_remove_outlined),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          _Header(employee),
          const SizedBox(height: 20),
          RowGroup(
            children: [
              _CopyTile(Icons.mail_outline_rounded, employee.email),
              if (private && employee.phone.isNotEmpty)
                _CopyTile(Icons.call_outlined, employee.phone),
              DetailRow('City', employee.city.isEmpty ? '–' : employee.city),
              DetailRow('Joined', Fmt.date(employee.joined)),
              DetailRow('Hours a week', '${employee.weeklyHours}'),
              if (private && employee.emergencyContact.isNotEmpty)
                DetailRow('Emergency', employee.emergencyContact),
            ],
          ),
          if (onboarding != null &&
              !onboarding.isComplete &&
              (private || access.canManage)) ...[
            const SectionHeader('Onboarding'),
            AppCard(
              onTap: () => context.push<void>(
                OnboardingDetailPage(onboardingId: onboarding.id),
              ),
              child: ShareRow(
                label: '${onboarding.doneCount} of ${onboarding.tasks.length}',
                value: onboarding.overdueCount(now) == 0
                    ? 'On track'
                    : '${onboarding.overdueCount(now)} overdue',
                share: onboarding.progress,
                color: context.colors.tertiary,
              ),
            ),
          ],
          if (manager != null) ...[
            const SectionHeader('Reports to'),
            RowGroup(children: [PersonTile(manager)]),
          ],
          if (reports.isNotEmpty) ...[
            SectionHeader('Direct reports (${reports.length})'),
            RowGroup(children: [for (final e in reports) PersonTile(e)]),
          ],
          if (private) ...[
            const SectionHeader('Leave'),
            BalanceCard(employeeId: employeeId),
            if (leave.isNotEmpty) ...[
              const SizedBox(height: 12),
              RowGroup(children: [for (final r in leave.take(4)) LeaveTile(r)]),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () =>
                  context.push<void>(TimesheetPage(employeeId: employeeId)),
              icon: const Icon(Icons.schedule_rounded),
              label: const Text('Open timesheet'),
            ),
            EmployeeDocuments(employeeId: employeeId),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.employee);

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final presence = context.presence(employee.id);
    return Column(
      children: [
        PresenceAvatar(employee, size: 92),
        const SizedBox(height: 14),
        Text(
          employee.name,
          textAlign: TextAlign.center,
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: 2),
        Muted(employee.role, center: true),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          children: [
            DepartmentPill(employee.department),
            TonePill(
              presence.label,
              icon: presence.icon,
              color: presence.color,
            ),
          ],
        ),
      ],
    );
  }
}

class _CopyTile extends StatelessWidget {
  const _CopyTile(this.icon, this.value);

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) => InfoTile(
    leading: IconTile(icon),
    title: value,
    trailing: const Icon(Icons.copy_rounded, size: 18),
    onTap: () {
      Clipboard.setData(ClipboardData(text: value));
      context.toast('Copied');
    },
  );
}
