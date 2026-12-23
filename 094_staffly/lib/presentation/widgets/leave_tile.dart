import 'package:staffly/core/core.dart';

import '../../domain/leave_request.dart';
import '../../domain/leave_rules.dart';
import '../cubits/people_desk.dart';
import '../pages/leave_page.dart';
import 'blocks.dart';
import 'styles.dart';
import 'tone_pill.dart';

class LeaveTile extends StatelessWidget {
  const LeaveTile(this.request, {super.key, this.showPerson = false});

  final LeaveRequest request;
  final bool showPerson;

  @override
  Widget build(BuildContext context) {
    final person = context.employee(request.employeeId);
    final days = formatDays(request.days(context.holidays));
    return InfoTile(
      onTap: () => context.push<void>(LeaveDetailPage(requestId: request.id)),
      leading: showPerson
          ? Avatar(person?.name ?? '?', size: 42)
          : IconTile(request.type.icon, color: request.type.color),
      title: showPerson
          ? person?.name ?? 'Former employee'
          : leaveRange(request),
      subtitle: showPerson
          ? '${request.type.label}, $days\n${leaveRange(request)}'
          : '${request.type.label}, $days',
      trailing: TonePill(request.status.label, color: request.status.color),
    );
  }
}
