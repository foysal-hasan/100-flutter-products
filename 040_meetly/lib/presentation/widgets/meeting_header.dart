import 'package:meetly/core/core.dart';

import '../../domain/live_session.dart';
import '../../domain/meeting.dart';
import '../../domain/meeting_insights.dart';
import '../../domain/person.dart';
import '../cubits/live_cubit.dart';
import '../meeting_context.dart';
import '../pages/live_page.dart';
import '../pages/minutes_page.dart';
import '../pages/person_page.dart';
import 'plan_next_sheet.dart';

/// Title, time, place, people and cost.
class MeetingHeader extends StatelessWidget {
  const MeetingHeader({super.key, required this.meeting});

  final Meeting meeting;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final over = meeting.actualMinutes - meeting.minutes;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(meeting.title, style: context.text.headlineSmall),
          if (meeting.purpose.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              meeting.purpose,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 14),
          _Line(
            Icons.schedule_rounded,
            '${dayLabel(meeting.start)}, ${timeSpan(meeting)}',
          ),
          if (meeting.place.isNotEmpty)
            _Line(Icons.place_outlined, meeting.place),
          if (prefs.showCost)
            _Line(
              Icons.savings_outlined,
              '${minutesLabel(meeting.actualMinutes)} for '
              '${countLabel(meeting.attendees.length, 'person', 'people')}, about '
              '${Fmt.money(meetingCost(meeting, prefs.hourlyCost), decimals: 0)}',
            ),
          if (meeting.isClosed && over > 5)
            _Line(
              Icons.timelapse_rounded,
              'Ran $over min over',
              color: context.alert,
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in meeting.attendees)
                if (id == myId)
                  Chip(
                    avatar: Avatar(context.personName(id), size: 24),
                    label: Text(context.shortName(id)),
                  )
                else
                  ActionChip(
                    avatar: Avatar(context.personName(id), size: 24),
                    label: Text(context.shortName(id)),
                    onPressed: () =>
                        context.push<void>(PersonPage(personId: id)),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.text, {this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(icon, size: 18, color: color ?? context.colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: context.text.bodyMedium?.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}

/// The next sensible step: start, resume, wrap up, read minutes or plan on.
class MeetingButtons extends StatelessWidget {
  const MeetingButtons({super.key, required this.meeting});

  final Meeting meeting;

  Future<void> _start(BuildContext context) async {
    context.read<LiveCubit>().start(meeting);
    await context.push<void>(LivePage(meetingId: meeting.id));
  }

  @override
  Widget build(BuildContext context) {
    final closed = meeting.isClosed;
    final late = meeting.needsClosing(DateTime.now()) && !meeting.isRunning;
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: closed
              ? FilledButton.icon(
                  onPressed: () =>
                      context.push<void>(MinutesPage(meetingId: meeting.id)),
                  icon: const Icon(Icons.article_outlined),
                  label: const Text('Minutes'),
                )
              : FilledButton.icon(
                  onPressed: () => _start(context),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(meeting.isRunning ? 'Resume' : 'Start'),
                ),
        ),
        Expanded(
          child: late
              ? OutlinedButton.icon(
                  onPressed: () => context.updateWithUndo(
                    meeting,
                    closeAsPlanned(meeting),
                    'Closed as planned',
                  ),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Close'),
                )
              : OutlinedButton.icon(
                  onPressed: () => showPlanNext(context, meeting),
                  icon: const Icon(Icons.next_plan_outlined),
                  label: const Text('Plan next'),
                ),
        ),
      ],
    );
  }
}
