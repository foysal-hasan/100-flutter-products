import 'package:staffly/core/core.dart';

import '../../domain/leave_request.dart';
import '../../domain/leave_rules.dart';
import '../cubits/people_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/decision_bar.dart';
import '../widgets/leave_tile.dart';
import '../widgets/styles.dart';
import '../widgets/tone_pill.dart';
import 'leave_page.dart';

class ApprovalsPage extends StatelessWidget {
  const ApprovalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final access = context.access;
    final visible = context.leave.where((r) => access.canDecide(r.employeeId));
    final pending =
        visible.where((r) => r.status == LeaveStatus.pending).toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final decided =
        visible.where((r) => r.status != LeaveStatus.pending).toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    return Scaffold(
      appBar: AppBar(title: const Text('Requests')),
      body: !access.canManage
          ? const EmptyState(
              icon: Icons.lock_outline_rounded,
              title: 'Only for managers',
              message: 'Your own requests are on the Leave tab.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              children: [
                SectionHeader(
                  'To decide (${pending.length})',
                  padding: const EdgeInsets.only(bottom: 12),
                ),
                if (pending.isEmpty)
                  const AppCard(child: Text('All requests are decided.')),
                for (final r in pending)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _RequestCard(r),
                  ),
                if (decided.isNotEmpty) ...[
                  const SectionHeader('Decided'),
                  RowGroup(
                    children: [
                      for (final r in decided.take(12))
                        LeaveTile(r, showPerson: true),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard(this.request);

  final LeaveRequest request;

  @override
  Widget build(BuildContext context) {
    final employee = context.employee(request.employeeId);
    if (employee == null) return const SizedBox.shrink();
    final conflicts = teamConflicts(request, context.employees, context.leave);
    final balance = leaveBalance(
      employee,
      context.leave,
      context.holidays,
      request.start.year,
    );
    return AppCard(
      onTap: () => context.push<void>(LeaveDetailPage(requestId: request.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 12,
            children: [
              Avatar(employee.name),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(employee.name, style: context.text.titleMedium),
                    Muted(leaveRange(request), maxLines: 1),
                  ],
                ),
              ),
            ],
          ),
          if (request.reason.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(request.reason),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              TonePill(
                '${request.type.label}, ${formatDays(request.days(context.holidays))}',
                icon: request.type.icon,
                color: request.type.color,
              ),
              if (request.type.usesAllowance)
                TonePill(
                  '${formatDays(balance.left)} left in ${request.start.year}',
                  color: context.colors.onSurfaceVariant,
                ),
              TonePill(
                conflicts.isEmpty
                    ? 'Nobody else away'
                    : '${conflicts.map((c) => c.$1.name.split(' ').first).toSet().join(', ')} also away',
                icon: Icons.groups_outlined,
                color: conflicts.isEmpty
                    ? const Color(0xFF059669)
                    : const Color(0xFFD97706),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.sheet<void>((_) => RejectSheet(request)),
                  child: const Text('Reject'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => approveLeave(context, request),
                  child: const Text('Approve'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
