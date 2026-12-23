import 'package:courseway/core/core.dart';

import '../../domain/course.dart';

/// One question with instant feedback. Wrong answers can be tried again.
class CheckCard extends StatefulWidget {
  const CheckCard({
    super.key,
    required this.item,
    required this.isDone,
    required this.onPassed,
  });

  final QuizItem item;
  final bool isDone;
  final VoidCallback onPassed;

  @override
  State<CheckCard> createState() => _CheckCardState();
}

class _CheckCardState extends State<CheckCard> {
  int? _picked;

  void _pick(int option) {
    setState(() => _picked = option);
    if (option == widget.item.answer) widget.onPassed();
  }

  @override
  Widget build(BuildContext context) {
    final isRight = _picked == widget.item.answer;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(widget.item.question, style: context.text.titleMedium),
          for (final (i, option) in widget.item.options.indexed)
            ChoiceRow(
              label: option,
              isPicked: _picked == i,
              isRight: i == widget.item.answer && (isRight || widget.isDone)
                  ? true
                  : _picked == i
                  ? false
                  : null,
              onTap: isRight ? null : () => _pick(i),
            ),
          if (_picked != null || widget.isDone)
            Text(
              isRight || (widget.isDone && _picked == null)
                  ? widget.item.why
                  : 'Not quite. Have another look at the lesson and try again.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// Selectable answer; [isRight] colours it once it is graded.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.label,
    required this.isPicked,
    this.isRight,
    this.onTap,
  });

  final String label;
  final bool isPicked;
  final bool? isRight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (isRight) {
      true => context.colors.primary,
      false => context.colors.error,
      null when isPicked => context.colors.tertiary,
      null => null,
    };
    return Material(
      color: color?.withValues(alpha: 0.12) ?? Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: color ?? context.colors.outlineVariant,
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            spacing: 12,
            children: [
              Icon(
                switch (isRight) {
                  true => Icons.check_circle_rounded,
                  false => Icons.cancel_rounded,
                  null when isPicked => Icons.radio_button_checked_rounded,
                  null => Icons.radio_button_off_rounded,
                },
                size: 22,
                color: color ?? context.colors.onSurfaceVariant,
              ),
              Expanded(child: Text(label, style: context.text.bodyLarge)),
            ],
          ),
        ),
      ),
    );
  }
}
