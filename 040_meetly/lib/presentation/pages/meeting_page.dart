import 'package:meetly/core/core.dart';

import '../../domain/agenda_template.dart';
import '../../domain/meeting.dart';
import '../../domain/scheduling.dart';
import '../meeting_context.dart';
import '../widgets/action_tile.dart';
import '../widgets/agenda_section.dart';
import '../widgets/decision_tile.dart';
import '../widgets/action_sheet.dart';
import '../widgets/decision_sheet.dart';
import '../widgets/meeting_header.dart';
import '../widgets/plan_next_sheet.dart';
import 'meeting_editor_page.dart';

/// Plan, record and result of one meeting.
class MeetingPage extends StatelessWidget {
  const MeetingPage({super.key, required this.meetingId});

  final String meetingId;

  void _delete(BuildContext context, Meeting meeting) {
    final cubit = context.meetingsCubit..remove(meeting.id);
    context
      ..undoable('${meeting.title} deleted', () => cubit.add(meeting))
      ..pop<void>();
  }

  void _saveTemplate(BuildContext context, Meeting meeting) {
    context.read<CollectionCubit<AgendaTemplate>>().add(
      AgendaTemplate.fromMeeting(meeting, newId()),
    );
    context.toast('Agenda saved as a template');
  }

  @override
  Widget build(BuildContext context) {
    final meeting = context.watchMeeting(meetingId);
    if (meeting == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'This meeting was deleted',
        ),
      );
    }
    final cubit = context.meetingsCubit;
    final series = seriesOf(meeting, context.watchMeetings());
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit meeting',
            onPressed: () =>
                context.push<void>(MeetingEditorPage(meeting: meeting)),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'More actions',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => showPlanNext(context, meeting),
                child: const Text('Plan the next one'),
              ),
              if (meeting.agenda.isNotEmpty)
                PopupMenuItem(
                  value: () => _saveTemplate(context, meeting),
                  child: const Text('Save agenda as template'),
                ),
              PopupMenuItem(
                value: () => _delete(context, meeting),
                child: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
        children: [
          MeetingHeader(meeting: meeting),
          const SizedBox(height: 14),
          MeetingButtons(meeting: meeting),
          AgendaSection(meeting: meeting),
          SectionHeader(
            'Decisions',
            actionLabel: 'Add decision',
            onAction: () => editDecision(context, meeting),
          ),
          if (meeting.decisions.isEmpty)
            const _Empty('What was agreed, in one sentence.')
          else
            ListCard(
              children: [
                for (final d in meeting.decisions)
                  DecisionTile(meeting: meeting, decision: d),
              ],
            ),
          SectionHeader(
            'Actions',
            actionLabel: 'Add action',
            onAction: () => editAction(context, meeting),
          ),
          if (meeting.actions.isEmpty)
            const _Empty('Who does what, by when.')
          else
            ListCard(
              children: [
                for (final a in meeting.actions)
                  ActionTile(meeting: meeting, action: a),
              ],
            ),
          if (meeting.parked.isNotEmpty) ...[
            const SectionHeader('Parked for later'),
            ListCard(
              children: [
                for (final p in meeting.parked)
                  ListTile(
                    leading: const Icon(Icons.local_parking_rounded),
                    title: Text(p),
                    trailing: IconButton(
                      tooltip: 'Remove $p',
                      onPressed: () => cubit.update(
                        meeting.copyWith(
                          parked: [
                            for (final other in meeting.parked)
                              if (other != p) other,
                          ],
                        ),
                      ),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
              ],
            ),
          ],
          if (meeting.notes.isNotEmpty) ...[
            const SectionHeader('Notes'),
            Text(meeting.notes, style: context.text.bodyLarge),
          ],
          if (meeting.isClosed) ...[
            const SectionHeader('Was it worth it?'),
            AppCard(
              child: Center(
                child: RatingStars(
                  meeting.rating.toDouble(),
                  size: 36,
                  onChanged: (r) => cubit.update(meeting.copyWith(rating: r)),
                ),
              ),
            ),
          ],
          if (series.length > 1) ...[
            const SectionHeader('In this series'),
            ListCard(
              children: [
                for (final m in series)
                  ListTile(
                    selected: m.id == meetingId,
                    leading: Icon(
                      m.isClosed
                          ? Icons.check_circle_rounded
                          : Icons.schedule_rounded,
                    ),
                    title: Text(Fmt.date(m.start)),
                    subtitle: Text(
                      m.isClosed
                          ? '${countLabel(m.decisions.length, 'decision')}, '
                                '${countLabel(m.actions.length, 'action')}'
                          : countLabel(m.agenda.length, 'topic'),
                    ),
                    onTap: m.id == meetingId
                        ? null
                        : () =>
                              context.push<void>(MeetingPage(meetingId: m.id)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}
