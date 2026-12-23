import 'package:meetcircle/core/core.dart';

import '../../domain/circle.dart';
import '../../domain/member.dart';
import 'lookups.dart';

/// Joins an open circle at once; asks the circle's question when private.
Future<void> joinCircle(BuildContext context, Circle circle) async {
  final cubit = context.read<CirclesCubit>();
  if (!circle.isPrivate) {
    await cubit.update(circle.join(me, DateTime.now()));
    return;
  }
  final note = await context.sheet<String>((_) => _QuestionSheet(circle));
  if (note != null) {
    await cubit.update(circle.join(me, DateTime.now(), note: note));
  }
}

class _QuestionSheet extends StatefulWidget {
  const _QuestionSheet(this.circle);

  final Circle circle;

  @override
  State<_QuestionSheet> createState() => _QuestionSheetState();
}

class _QuestionSheetState extends State<_QuestionSheet> {
  final _form = GlobalKey<FormState>();
  final _answer = TextEditingController();

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Ask to join', style: context.text.titleLarge),
        const SizedBox(height: 4),
        Text(
          'The organiser reads your answer and decides.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _answer,
          minLines: 2,
          maxLines: 5,
          maxLength: 200,
          validator: widget.circle.question.isEmpty
              ? null
              : Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: widget.circle.question.isEmpty
                ? 'Say hello (optional)'
                : widget.circle.question,
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) context.pop(_answer.text);
          },
          child: const Text('Send request'),
        ),
      ],
    ),
  );
}
