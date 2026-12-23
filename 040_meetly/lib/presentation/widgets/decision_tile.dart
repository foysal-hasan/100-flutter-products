import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../pages/decision_page.dart';

class DecisionTile extends StatelessWidget {
  const DecisionTile({
    super.key,
    required this.meeting,
    required this.decision,
    this.showMeeting = false,
  });

  final Meeting meeting;
  final Decision decision;
  final bool showMeeting;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    leading: Icon(
      decision.isActive ? Icons.gavel_rounded : Icons.history_rounded,
      color: decision.isActive
          ? context.colors.primary
          : context.colors.onSurfaceVariant,
    ),
    title: Text(
      decision.text,
      style: context.text.titleSmall?.copyWith(
        fontSize: 15,
        decoration: decision.isActive ? null : TextDecoration.lineThrough,
      ),
    ),
    subtitle: showMeeting
        ? Text('${meeting.title}, ${Fmt.date(meeting.start)}')
        : decision.reason.isEmpty
        ? null
        : Text(decision.reason, maxLines: 2, overflow: TextOverflow.ellipsis),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push<void>(
      DecisionPage(meetingId: meeting.id, decisionId: decision.id),
    ),
  );
}
