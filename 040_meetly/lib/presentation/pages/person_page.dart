import 'package:meetly/core/core.dart';

import '../../domain/follow_ups.dart';
import '../../domain/person.dart';
import '../meeting_context.dart';
import '../widgets/action_tile.dart';
import '../widgets/person_form.dart';
import 'meeting_editor_page.dart';
import 'meeting_page.dart';

/// What a colleague owes, delivered and shares with you.
class PersonPage extends StatelessWidget {
  const PersonPage({super.key, required this.personId});

  final String personId;

  /// People with open actions stay until those are finished or reassigned.
  void _delete(BuildContext context, Person person) {
    final open = followUps(
      context.meetingsCubit.items,
    ).any((f) => f.action.ownerId == personId && !f.action.done);
    if (open) {
      return context.toast('Reassign their open actions first');
    }
    final cubit = context.read<CollectionCubit<Person>>()..remove(personId);
    context
      ..undoable('${person.name} removed', () => cubit.add(person))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final person = context.watch<CollectionCubit<Person>>().byId(personId);
    if (person == null) return Scaffold(appBar: AppBar());
    final meetings =
        context
            .watchMeetings()
            .where((m) => m.attendees.contains(personId))
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    final actions = followUps(
      context.watchMeetings(),
    ).where((f) => f.action.ownerId == personId).toList();
    final open = actions.where((f) => !f.action.done).toList();
    final rate = punctuality(actions);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit person',
            onPressed: () =>
                context.sheet<void>((_) => PersonForm(person: person)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Remove person',
            onPressed: () => _delete(context, person),
            icon: const Icon(Icons.person_remove_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Row(
            children: [
              Avatar(person.name, size: 68),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(person.name, style: context.text.headlineSmall),
                    Text(
                      [
                        for (final line in [person.role, person.email])
                          if (line.isNotEmpty) line,
                      ].join('\n'),
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            spacing: 10,
            children: [
              for (final (label, value) in [
                ('Meetings', '${meetings.length}'),
                ('Open actions', '${open.length}'),
                ('On time', rate == null ? '–' : Fmt.percent(rate)),
              ])
                Expanded(
                  child: StatTile(label: label, value: value),
                ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () =>
                context.push<void>(MeetingEditorPage(personId: personId)),
            icon: const Icon(Icons.event_rounded),
            label: Text('Meet ${person.name.split(' ').first}'),
          ),
          if (open.isNotEmpty) ...[
            const SectionHeader('Open actions'),
            ListCard(
              children: [
                for (final f in open)
                  ActionTile(
                    meeting: f.meeting,
                    action: f.action,
                    showMeeting: true,
                  ),
              ],
            ),
          ],
          const SectionHeader('Meetings together'),
          if (meetings.isEmpty)
            const AppCard(child: Text('You have not met yet'))
          else
            ListCard(
              children: [
                for (final m in meetings.take(8))
                  ListTile(
                    title: Text(m.title),
                    subtitle: Text('${dayLabel(m.start)}, ${timeSpan(m)}'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        context.push<void>(MeetingPage(meetingId: m.id)),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
