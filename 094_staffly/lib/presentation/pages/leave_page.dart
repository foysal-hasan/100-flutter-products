import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/leave_request.dart';
import '../../domain/leave_rules.dart';
import '../cubits/people_desk.dart';
import '../widgets/balance_card.dart';
import '../widgets/blocks.dart';
import '../widgets/decision_bar.dart';
import '../widgets/leave_tile.dart';
import '../widgets/person_bits.dart';
import '../widgets/styles.dart';
import '../widgets/tone_pill.dart';
import 'approvals_page.dart';
import 'leave_calendar_page.dart';
import 'leave_form_page.dart';

/// The user's own leave.
class LeavePage extends StatefulWidget {
  const LeavePage({super.key});

  @override
  State<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends State<LeavePage> {
  var _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final own = context.leave
        .where((r) => r.employeeId == currentEmployeeId)
        .toList();
    final upcoming =
        own
            .where((r) => r.status.isLive && !r.end.isBefore(now.dateOnly))
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final past =
        own
            .where(
              (r) =>
                  !upcoming.contains(r) &&
                  (r.start.year == _year || r.end.year == _year),
            )
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave'),
        actions: [
          if (context.access.canManage)
            IconButton(
              tooltip: 'Requests to decide',
              onPressed: () => context.push<void>(const ApprovalsPage()),
              icon: const Icon(Icons.how_to_reg_outlined),
            ),
          IconButton(
            tooltip: 'Team calendar',
            onPressed: () => context.push<void>(const LeaveCalendarPage()),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_leave',
        onPressed: () => context.push<void>(const LeaveFormPage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Request leave'),
      ),
      body: CollectionView<LeaveRequest>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            ChoiceChips<int>(
              values: [now.year - 1, now.year, now.year + 1],
              selected: _year,
              onSelected: (y) => setState(() => _year = y),
            ),
            const SizedBox(height: 14),
            BalanceCard(year: _year),
            const SectionHeader('Upcoming'),
            if (upcoming.isEmpty)
              const AppCard(child: Text('No time off planned.'))
            else
              RowGroup(children: [for (final r in upcoming) LeaveTile(r)]),
            if (past.isNotEmpty) ...[
              SectionHeader('History $_year'),
              RowGroup(children: [for (final r in past) LeaveTile(r)]),
            ],
          ],
        ),
      ),
    );
  }
}

class LeaveDetailPage extends StatelessWidget {
  const LeaveDetailPage({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CollectionCubit<LeaveRequest>>().byId(
      requestId,
    );
    final employee = request == null
        ? null
        : context.employee(request.employeeId);
    if (request == null || employee == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_outlined,
          title: 'This request no longer exists',
        ),
      );
    }
    final access = context.access;
    final conflicts = teamConflicts(request, context.employees, context.leave);
    final canDecide =
        request.status == LeaveStatus.pending &&
        access.canDecide(request.employeeId);
    final canCancel =
        request.employeeId == currentEmployeeId &&
        request.canCancel(DateTime.now());
    return Scaffold(
      appBar: AppBar(title: Text(request.type.label)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatDays(request.days(context.holidays)),
                        style: context.text.headlineMedium,
                      ),
                    ),
                    TonePill(request.status.label, color: request.status.color),
                  ],
                ),
                const SizedBox(height: 4),
                Text(leaveRange(request), style: context.text.titleMedium),
                const SizedBox(height: 2),
                const Muted('Weekends and public holidays are not counted.'),
                if (request.reason.isNotEmpty) ...[
                  const Divider(height: 28),
                  Text(request.reason, style: context.text.bodyLarge),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          RowGroup(children: [PersonTile(employee)]),
          if (request.decidedBy.isNotEmpty) ...[
            const SectionHeader('Decision'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    '${request.status.label} by ${request.decidedBy}',
                    style: context.text.titleSmall,
                  ),
                  if (request.comment.isNotEmpty) Text(request.comment),
                ],
              ),
            ),
          ],
          if (request.status == LeaveStatus.pending) ...[
            const SectionHeader('Same department, same days'),
            if (conflicts.isEmpty)
              const Callout(
                'Nobody else is away.',
                icon: Icons.check_circle_outline_rounded,
                color: Color(0xFF059669),
              )
            else
              RowGroup(
                children: [
                  for (final (e, r) in conflicts)
                    PersonTile(e, subtitle: leaveRange(r)),
                ],
              ),
          ],
          if (canDecide && request.type.usesAllowance) ...[
            const SectionHeader('Balance'),
            BalanceCard(
              employeeId: request.employeeId,
              year: request.start.year,
            ),
          ],
          if (canCancel) ...[
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () async {
                final desk = PeopleDesk.of(context);
                final confirmed = await context.confirm(
                  title: 'Cancel this leave?',
                  message: 'The days return to your balance.',
                  action: 'Cancel leave',
                );
                if (confirmed) {
                  await desk.decideLeave(request, LeaveStatus.cancelled);
                }
              },
              child: const Text('Cancel this leave'),
            ),
          ],
        ],
      ),
      bottomNavigationBar: canDecide ? DecisionBar(request) : null,
    );
  }
}
