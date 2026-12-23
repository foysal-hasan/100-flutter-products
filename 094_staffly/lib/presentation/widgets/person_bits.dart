import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/leave_rules.dart';
import '../../domain/time_entry.dart';
import '../cubits/people_desk.dart';
import '../pages/employee_page.dart';
import 'blocks.dart';
import 'styles.dart';
import 'tone_pill.dart';

extension PresenceContext on BuildContext {
  Presence presence(String employeeId) {
    final now = DateTime.now();
    return presenceOf(
      employeeId,
      entries: timeEntries,
      away: awayOn(now, leave),
      now: now,
    );
  }
}

/// Avatar with a presence dot.
class PresenceAvatar extends StatelessWidget {
  const PresenceAvatar(this.employee, {super.key, this.size = 44});

  final Employee employee;
  final double size;

  @override
  Widget build(BuildContext context) {
    final presence = context.presence(employee.id);
    final dot = size * 0.3;
    return Semantics(
      label: '${employee.name}, ${presence.label}',
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Avatar(employee.name, size: size),
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: dot,
              height: dot,
              decoration: BoxDecoration(
                color: presence.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.colors.surfaceContainerLow,
                  width: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PersonTile extends StatelessWidget {
  const PersonTile(this.employee, {super.key, this.subtitle, this.trailing});

  final Employee employee;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => InfoTile(
    leading: PresenceAvatar(employee, size: 42),
    title: employee.name,
    subtitle: subtitle ?? employee.role,
    trailing: trailing ?? const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push<void>(EmployeePage(employeeId: employee.id)),
  );
}

class DepartmentPill extends StatelessWidget {
  const DepartmentPill(this.department, {super.key});

  final String department;

  @override
  Widget build(BuildContext context) =>
      TonePill(department, color: departmentColor(department));
}
