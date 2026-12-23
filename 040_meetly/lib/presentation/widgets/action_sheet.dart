import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../../domain/person.dart';
import '../cubits/prefs_cubit.dart';
import '../meeting_context.dart';
import '../pages/meeting_page.dart';
import 'item_sheet.dart';
import 'people_widgets.dart';

/// Adds an action to [meeting] or edits [action].
Future<void> editAction(
  BuildContext context,
  Meeting meeting, [
  ActionItem? action,
]) =>
    context.sheet<void>((_) => _ActionSheet(meeting: meeting, action: action));

class _ActionSheet extends StatefulWidget {
  const _ActionSheet({required this.meeting, this.action});

  final Meeting meeting;
  final ActionItem? action;

  @override
  State<_ActionSheet> createState() => _ActionSheetState();
}

class _ActionSheetState extends State<_ActionSheet> {
  late final _text = TextEditingController(text: widget.action?.text);
  late String _ownerId =
      widget.action?.ownerId ?? widget.meeting.attendees.firstOrNull ?? myId;
  late bool _urgent = widget.action?.urgent ?? false;
  late DateTime _due =
      widget.action?.due ?? _inDays(context.read<PrefsCubit>().state.dueDays);

  static DateTime _inDays(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + days, 17);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final due = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (due != null && mounted) {
      setState(() => _due = DateTime(due.year, due.month, due.day, 17));
    }
  }

  void _save() {
    final base =
        widget.action ??
        ActionItem(id: newId(), text: '', ownerId: _ownerId, due: _due);
    context.meetingsCubit.update(
      widget.meeting.withAction(
        base.copyWith(
          text: _text.text.trim(),
          ownerId: _ownerId,
          due: _due,
          urgent: _urgent,
        ),
      ),
    );
    context.pop();
  }

  void _delete(ActionItem action) {
    context
      ..updateWithUndo(
        widget.meeting,
        widget.meeting.copyWith(
          actions: [
            for (final a in widget.meeting.actions)
              if (a.id != action.id) a,
          ],
        ),
        'Action removed',
      )
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) => ItemSheet(
    title: widget.action == null ? 'Action item' : 'Edit action',
    hint: 'Start with a verb',
    text: _text,
    onChanged: () => setState(() {}),
    onSave: _save,
    onDelete: widget.action == null ? null : () => _delete(widget.action!),
    children: [
      const SizedBox(height: 14),
      Text('Who', style: context.text.labelLarge),
      const SizedBox(height: 8),
      PeoplePicker(
        ids: {...widget.meeting.attendees, _ownerId}.toList(),
        selected: {_ownerId},
        onToggle: (id) => setState(() => _ownerId = id),
      ),
      const SizedBox(height: 14),
      Text('By when', style: context.text.labelLarge),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (label, days) in const [
            ('Tomorrow', 1),
            ('3 days', 3),
            ('A week', 7),
            ('Two weeks', 14),
          ])
            ActionChip(
              label: Text(label),
              onPressed: () => setState(() => _due = _inDays(days)),
            ),
          ActionChip(
            avatar: const Icon(Icons.event_rounded, size: 18),
            backgroundColor: context.colors.primary.withValues(alpha: 0.12),
            label: Text(Fmt.weekday(_due)),
            onPressed: _pickDue,
          ),
        ],
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Urgent'),
        value: _urgent,
        onChanged: (v) => setState(() => _urgent = v),
      ),
      if (widget.action != null)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.groups_outlined),
          title: Text(widget.meeting.title),
          subtitle: Text('Agreed ${Fmt.date(widget.meeting.start)}'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => MeetingPage(meetingId: widget.meeting.id),
            ),
          ),
        ),
    ],
  );
}
