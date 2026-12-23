import 'package:meetly/core/core.dart';

import '../../domain/agenda_template.dart';
import '../../domain/meeting.dart';
import '../meeting_context.dart';
import 'topic_sheet.dart';

/// Topics in order, with their time against the length of the meeting.
class AgendaSection extends StatelessWidget {
  const AgendaSection({super.key, required this.meeting});

  final Meeting meeting;

  Future<void> _useTemplate(BuildContext context) async {
    final cubit = context.meetingsCubit;
    final template = await context.sheet<AgendaTemplate>(
      (_) => const _TemplateSheet(),
    );
    if (template == null) return;
    await cubit.update(
      meeting.copyWith(
        purpose: meeting.purpose.isEmpty ? template.purpose : null,
        agenda: template.agenda(newId),
      ),
    );
  }

  void _reorder(BuildContext context, int from, int to) {
    final agenda = [...meeting.agenda];
    agenda.insert(to, agenda.removeAt(from));
    context.meetingsCubit.update(meeting.copyWith(agenda: agenda));
  }

  @override
  Widget build(BuildContext context) {
    final over = meeting.plannedMinutes - meeting.minutes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'Agenda',
          actionLabel: 'Add topic',
          onAction: () => editTopic(context, meeting),
        ),
        if (meeting.agenda.isEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('No topics yet. Without one, is it a meeting?'),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _useTemplate(context),
                  icon: const Icon(Icons.dashboard_customize_outlined),
                  label: const Text('Use a template'),
                ),
              ],
            ),
          )
        else ...[
          if (over > 0 && !meeting.isClosed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Topics need $over min more than planned',
                style: context.text.bodyMedium?.copyWith(color: context.alert),
              ),
            ),
          Card(
            child: ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: meeting.agenda.length,
              onReorderItem: (from, to) => _reorder(context, from, to),
              itemBuilder: (context, i) => _TopicTile(
                key: ValueKey(meeting.agenda[i].id),
                index: i,
                meeting: meeting,
                topic: meeting.agenda[i],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({
    super.key,
    required this.index,
    required this.meeting,
    required this.topic,
  });

  final int index;
  final Meeting meeting;
  final AgendaItem topic;

  @override
  Widget build(BuildContext context) {
    final spent = (topic.secondsSpent / 60).round();
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return InkWell(
      onTap: () => editTopic(context, meeting, topic),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
        child: Row(
          children: [
            Checkbox(
              value: topic.done,
              onChanged: (_) =>
                  context.meetingsCubit.update(meeting.toggleAgenda(topic.id)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(topic.text, style: context.text.titleSmall),
                    Text(
                      [
                        if (topic.ownerId.isNotEmpty)
                          context.shortName(topic.ownerId),
                        if (spent > 0)
                          '$spent of ${topic.minutes} min'
                        else
                          '${topic.minutes} min',
                      ].join(' · '),
                      style: spent > topic.minutes
                          ? muted?.copyWith(color: context.alert)
                          : muted,
                    ),
                    if (topic.notes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          topic.notes,
                          style: context.text.bodyMedium,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!meeting.isClosed)
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(
                    Icons.drag_indicator_rounded,
                    semanticLabel: 'Move ${topic.text}',
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TemplateSheet extends StatelessWidget {
  const _TemplateSheet();

  @override
  Widget build(BuildContext context) {
    final templates = context
        .watch<CollectionCubit<AgendaTemplate>>()
        .state
        .items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Use a template', style: context.text.titleLarge),
        const SizedBox(height: 8),
        if (templates.isEmpty) const Text('You have no templates yet.'),
        for (final t in templates)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.name),
            subtitle: Text(
              '${countLabel(t.topics.length, 'topic')}, ${minutesLabel(t.minutes)}',
            ),
            onTap: () => context.pop(t),
          ),
      ],
    );
  }
}
