import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../meeting_context.dart';
import 'action_sheet.dart';

/// An action with its checkbox. Tapping opens the edit sheet.
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.meeting,
    required this.action,
    this.showMeeting = false,
  });

  final Meeting meeting;
  final ActionItem action;
  final bool showMeeting;

  @override
  Widget build(BuildContext context) {
    final overdue = action.isOverdue(DateTime.now());
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return InkWell(
      onTap: () => editAction(context, meeting, action),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 14, 6),
        child: Row(
          children: [
            Checkbox(
              value: action.done,
              shape: const CircleBorder(),
              onChanged: (_) => context.updateWithUndo(
                meeting,
                meeting.toggleAction(action.id, DateTime.now()),
                action.done ? 'Reopened' : 'Done: ${action.text}',
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Row(
                    children: [
                      if (action.urgent && !action.done)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.priority_high_rounded,
                            size: 16,
                            semanticLabel: 'Urgent',
                            color: context.alert,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          action.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall?.copyWith(
                            fontSize: 15,
                            decoration: action.done
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: action.done
                              ? 'Done ${Fmt.dayMonth(action.completedAt!)}'
                              : 'Due ${_due(action.due)}',
                          style: overdue
                              ? TextStyle(
                                  color: context.colors.error,
                                  fontWeight: FontWeight.w600,
                                )
                              : null,
                        ),
                        if (showMeeting) TextSpan(text: ' · ${meeting.title}'),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Avatar(context.personName(action.ownerId), size: 32),
          ],
        ),
      ),
    );
  }
}

/// Relative words in lower case, dates as they are.
String _due(DateTime day) {
  final label = dayLabel(day);
  return label.contains(',') ? label : label.toLowerCase();
}

/// Card with dividers between [children].
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const Divider(indent: 16),
          child,
        ],
      ],
    ),
  );
}
