import 'package:meetcircle/core/core.dart';

/// Asks the host why an event is called off. Null keeps the event.
Future<String?> askCancelReason(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _CancelDialog());

class _CancelDialog extends StatefulWidget {
  const _CancelDialog();

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Cancel this event?'),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _reason,
        autofocus: true,
        maxLength: 160,
        minLines: 2,
        maxLines: 4,
        validator: Validators.required,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Reason',
          helperText: 'Everyone who answered will see it',
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => context.pop<void>(),
        child: const Text('Keep event'),
      ),
      TextButton(
        onPressed: () {
          if (_form.currentState!.validate()) context.pop(_reason.text);
        },
        child: const Text('Cancel event'),
      ),
    ],
  );
}
