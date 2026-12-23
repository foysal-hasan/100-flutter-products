import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/leave_request.dart';
import '../../domain/leave_rules.dart';
import '../cubits/people_desk.dart';
import '../widgets/balance_card.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

class LeaveFormPage extends StatefulWidget {
  const LeaveFormPage({super.key});

  @override
  State<LeaveFormPage> createState() => _LeaveFormPageState();
}

class _LeaveFormPageState extends State<LeaveFormPage> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  var _type = LeaveType.annual;
  var _half = false;
  late var _start = _nextMonday();
  late var _end = _start;

  static DateTime _nextMonday() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 8 - now.weekday);
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  LeaveRequest get _request => LeaveRequest(
    id: newId(),
    employeeId: currentEmployeeId,
    start: _start,
    end: _end,
    reason: _reason.text.trim(),
    type: _type,
    halfDay: _half && _start.isSameDay(_end),
  );

  void _send() {
    PeopleDesk.of(context).requestLeave(_request);
    context
      ..pop<void>()
      ..toast('Request sent to your manager');
  }

  @override
  Widget build(BuildContext context) {
    final employee = context.employee(currentEmployeeId);
    if (employee == null) return Scaffold(appBar: AppBar());
    final request = _request;
    final holidays = context.holidays;
    final problem = leaveProblem(
      request,
      employee: employee,
      requests: context.leave,
      holidays: holidays,
      now: DateTime.now(),
    );
    final free = holidays
        .where((h) => request.covers(h.date) && h.date.weekday < 6)
        .toList();
    final conflicts = teamConflicts(request, context.employees, context.leave);
    return FormScaffold(
      title: 'Request leave',
      formKey: _form,
      submitLabel: problem == null
          ? 'Request ${formatDays(request.days(holidays))}'
          : 'Request leave',
      onSubmit: problem == null ? _send : null,
      children: [
        WrapChips<LeaveType>(
          values: LeaveType.values,
          selected: _type,
          labelOf: (t) => t.label,
          onSelected: (t) => setState(() => _type = t),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: DateField(
                label: 'First day',
                value: _start,
                onChanged: (d) => setState(() {
                  _start = d;
                  if (_end.isBefore(d)) _end = d;
                }),
              ),
            ),
            Expanded(
              child: DateField(
                label: 'Last day',
                value: _end,
                onChanged: (d) => setState(() => _end = d),
              ),
            ),
          ],
        ),
        if (_start.isSameDay(_end))
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Half day'),
            value: _half,
            onChanged: (v) => setState(() => _half = v),
          ),
        TextFormField(
          controller: _reason,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Note (optional)'),
        ),
        if (problem != null)
          Callout(
            problem,
            icon: Icons.error_outline_rounded,
            color: context.colors.error,
          ),
        if (free.isNotEmpty)
          Callout(
            'Not counted: ${free.map((h) => h.name).join(', ')}.',
            icon: Icons.celebration_outlined,
            color: context.colors.tertiary,
          ),
        if (conflicts.isNotEmpty)
          Callout(
            'Also away: ${conflicts.map((c) => c.$1.name.split(' ').first).toSet().join(', ')}. You can still ask.',
            icon: Icons.groups_outlined,
            color: const Color(0xFFD97706),
          ),
        if (_type.usesAllowance)
          BalanceCard(year: _start.year, showAction: false),
      ],
    );
  }
}
