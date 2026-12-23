import 'package:staffly/core/core.dart';

import '../../domain/leave_request.dart';
import '../cubits/people_desk.dart';
import 'blocks.dart';
import 'form_fields.dart';

/// Approve or reject, with undo.
class DecisionBar extends StatelessWidget {
  const DecisionBar(this.request, {super.key});

  final LeaveRequest request;

  @override
  Widget build(BuildContext context) => BottomBar(
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => context.sheet<void>((_) => RejectSheet(request)),
            child: const Text('Reject'),
          ),
        ),
        Expanded(
          child: FilledButton(
            onPressed: () => approveLeave(context, request),
            child: const Text('Approve'),
          ),
        ),
      ],
    ),
  );
}

void approveLeave(BuildContext context, LeaveRequest request) {
  final desk = PeopleDesk.of(context)
    ..decideLeave(request, LeaveStatus.approved);
  context.undoToast('Leave approved', () => desk.undoDecision(request));
}

/// A rejection always comes with a reason.
class RejectSheet extends StatefulWidget {
  const RejectSheet(this.request, {super.key});

  final LeaveRequest request;

  @override
  State<RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends State<RejectSheet> {
  final _form = GlobalKey<FormState>();
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final desk = PeopleDesk.of(context)
      ..decideLeave(
        widget.request,
        LeaveStatus.rejected,
        comment: _comment.text,
      );
    context
      ..undoToast('Leave rejected', () => desk.undoDecision(widget.request))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Reject this request', style: context.text.titleLarge),
        const Muted('Say why and suggest other days when you can.'),
        TextFormField(
          controller: _comment,
          autofocus: true,
          minLines: 3,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Your message'),
          validator: Validators.required,
        ),
        FilledButton(onPressed: _save, child: const Text('Send rejection')),
      ],
    ),
  );
}
