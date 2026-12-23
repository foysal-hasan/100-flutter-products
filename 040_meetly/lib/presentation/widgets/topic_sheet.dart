import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../meeting_context.dart';
import 'item_sheet.dart';
import 'people_widgets.dart';

/// Adds a topic to [meeting] or edits [topic].
Future<void> editTopic(
  BuildContext context,
  Meeting meeting, [
  AgendaItem? topic,
]) => context.sheet<void>((_) => _TopicSheet(meeting: meeting, topic: topic));

class _TopicSheet extends StatefulWidget {
  const _TopicSheet({required this.meeting, this.topic});

  final Meeting meeting;
  final AgendaItem? topic;

  @override
  State<_TopicSheet> createState() => _TopicSheetState();
}

class _TopicSheetState extends State<_TopicSheet> {
  late final _text = TextEditingController(text: widget.topic?.text);
  late int _minutes = widget.topic?.minutes ?? 10;
  late String _ownerId = widget.topic?.ownerId ?? '';

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final base = widget.topic ?? AgendaItem(id: newId(), text: '');
    context.meetingsCubit.update(
      widget.meeting.withTopic(
        base.copyWith(
          text: _text.text.trim(),
          minutes: _minutes,
          ownerId: _ownerId,
        ),
      ),
    );
    context.pop();
  }

  void _delete(AgendaItem topic) {
    context
      ..updateWithUndo(
        widget.meeting,
        widget.meeting.copyWith(
          agenda: [
            for (final a in widget.meeting.agenda)
              if (a.id != topic.id) a,
          ],
        ),
        'Topic removed',
      )
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) => ItemSheet(
    title: widget.topic == null ? 'Agenda topic' : 'Edit topic',
    hint: 'What needs talking about?',
    text: _text,
    onChanged: () => setState(() {}),
    onSave: _save,
    onDelete: widget.topic == null ? null : () => _delete(widget.topic!),
    children: [
      const SizedBox(height: 14),
      Text('Time', style: context.text.labelLarge),
      const SizedBox(height: 8),
      ChoiceChips<int>(
        values: {5, 10, 15, 20, 30, 45, _minutes}.toList()..sort(),
        selected: _minutes,
        labelOf: minutesLabel,
        onSelected: (m) => setState(() => _minutes = m),
      ),
      const SizedBox(height: 14),
      Text('Led by', style: context.text.labelLarge),
      const SizedBox(height: 8),
      PeoplePicker(
        ids: widget.meeting.attendees,
        selected: {_ownerId},
        onToggle: (id) => setState(() => _ownerId = _ownerId == id ? '' : id),
      ),
    ],
  );
}
