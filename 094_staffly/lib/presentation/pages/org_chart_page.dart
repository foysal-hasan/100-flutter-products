import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../cubits/people_desk.dart';
import '../widgets/person_bits.dart';
import '../widgets/styles.dart';
import 'employee_page.dart';

/// Collapsible tree of reporting lines.
class OrgChartPage extends StatefulWidget {
  const OrgChartPage({super.key});

  @override
  State<OrgChartPage> createState() => _OrgChartPageState();
}

class _OrgChartPageState extends State<OrgChartPage> {
  final _collapsed = <String>{};

  List<Widget> _branch(List<Employee> all, String? managerId, int depth) {
    final known = {for (final e in all) e.id};
    final level = all
        .where(
          (e) => managerId == null
              ? e.managerId == null || !known.contains(e.managerId)
              : e.managerId == managerId,
        )
        .toList();
    return [
      for (final e in level) ...[
        _Node(
          employee: e,
          depth: depth,
          reports: all.where((r) => r.managerId == e.id).length,
          isOpen: !_collapsed.contains(e.id),
          onToggle: () => setState(
            () => _collapsed.contains(e.id)
                ? _collapsed.remove(e.id)
                : _collapsed.add(e.id),
          ),
        ),
        if (!_collapsed.contains(e.id)) ..._branch(all, e.id, depth + 1),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final all = context.employees;
    final managers = all
        .where((e) => all.any((r) => r.managerId == e.id))
        .map((e) => e.id);
    final allClosed = managers.every(_collapsed.contains);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Organisation'),
        actions: [
          TextButton(
            onPressed: () => setState(() {
              allClosed ? _collapsed.clear() : _collapsed.addAll(managers);
            }),
            child: Text(allClosed ? 'Open all' : 'Close all'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: _branch(all, null, 0),
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({
    required this.employee,
    required this.depth,
    required this.reports,
    required this.isOpen,
    required this.onToggle,
  });

  final Employee employee;
  final int depth;
  final int reports;
  final bool isOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      children: [
        for (var i = 0; i < depth; i++)
          SizedBox(
            width: 22,
            child: Center(
              child: Container(width: 2, color: context.colors.outlineVariant),
            ),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
              onTap: () =>
                  context.push<void>(EmployeePage(employeeId: employee.id)),
              child: Row(
                children: [
                  Container(
                    width: 5,
                    height: 64,
                    color: departmentColor(employee.department),
                  ),
                  const SizedBox(width: 10),
                  PresenceAvatar(employee, size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          employee.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall,
                        ),
                        Text(
                          employee.role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (reports > 0)
                    TextButton.icon(
                      onPressed: onToggle,
                      iconAlignment: IconAlignment.end,
                      icon: Icon(
                        isOpen
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                      ),
                      label: Text('$reports'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
