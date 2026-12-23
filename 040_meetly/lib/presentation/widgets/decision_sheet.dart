import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../meeting_context.dart';
import 'item_sheet.dart';
import 'people_widgets.dart';

/// Adds a decision to [meeting] or edits [decision].
Future<void> editDecision(
  BuildContext context,
  Meeting meeting, [
  Decision? decision,
]) => context.sheet<void>(
  (_) => _DecisionSheet(meeting: meeting, decision: decision),
);

class _DecisionSheet extends StatefulWidget {
  const _DecisionSheet({required this.meeting, this.decision});

  final Meeting meeting;
  final Decision? decision;

  @override
  State<_DecisionSheet> createState() => _DecisionSheetState();
}

class _DecisionSheetState extends State<_DecisionSheet> {
  late final _text = TextEditingController(text: widget.decision?.text);
  late final _reason = TextEditingController(text: widget.decision?.reason);
  late String _ownerId = widget.decision?.ownerId ?? '';

  @override
  void dispose() {
    _text.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _save() {
    final base = widget.decision ?? Decision(id: newId(), text: '');
    context.meetingsCubit.update(
      widget.meeting.withDecision(
        base.copyWith(
          text: _text.text.trim(),
          reason: _reason.text.trim(),
          ownerId: _ownerId,
        ),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) => ItemSheet(
    title: widget.decision == null ? 'Decision' : 'Edit decision',
    hint: 'We will...',
    text: _text,
    onChanged: () => setState(() {}),
    onSave: _save,
    children: [
      const SizedBox(height: 12),
      TextField(
        controller: _reason,
        minLines: 2,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Why? Your future self asks',
        ),
      ),
      const SizedBox(height: 14),
      Text('Made by', style: context.text.labelLarge),
      const SizedBox(height: 8),
      PeoplePicker(
        ids: widget.meeting.attendees,
        selected: {_ownerId},
        onToggle: (id) => setState(() => _ownerId = _ownerId == id ? '' : id),
      ),
    ],
  );
}
