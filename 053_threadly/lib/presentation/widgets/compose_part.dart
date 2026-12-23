import 'package:threadly/core/core.dart';

import '../../domain/note.dart';
import 'lookups.dart';

/// One note of a thread being written, with its own character budget.
class ComposePart extends StatelessWidget {
  const ComposePart({
    super.key,
    required this.controller,
    required this.index,
    required this.isLast,
    required this.onRemove,
  });

  final TextEditingController controller;
  final int index;
  final bool isLast;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          children: [
            Avatar(context.nameOf('me'), size: 36),
            if (!isLast)
              Expanded(
                child: Container(
                  width: 2,
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  color: context.colors.outlineVariant,
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                autofocus: isLast,
                minLines: isLast ? 3 : 1,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                style: context.text.bodyLarge?.copyWith(
                  fontSize: 18,
                  height: 1.4,
                ),
                decoration: InputDecoration(
                  hintText: index == 0 ? 'What is worth saying?' : 'And then?',
                  filled: false,
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.only(top: 6),
                ),
              ),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) =>
                    _Budget(controller.text, onRemove: onRemove),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Budget extends StatelessWidget {
  const _Budget(this.text, {required this.onRemove});

  final String text;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final left = remainingCharacters(text);
    final tone = left < 0
        ? context.colors.error
        : left < 20
        ? const Color(0xFFD97706)
        : context.colors.onSurfaceVariant;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              value: (1 - left / Note.maxLength).clamp(0.0, 1.0),
              strokeWidth: 2.5,
              color: tone,
              backgroundColor: context.colors.outlineVariant,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            left < 0 ? '${-left} over' : '$left left',
            style: context.text.labelMedium?.copyWith(color: tone),
          ),
          const Spacer(),
          if (onRemove != null)
            IconButton(
              tooltip: 'Remove part',
              iconSize: 19,
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded),
            ),
        ],
      ),
    );
  }
}

class ComposeToolbar extends StatelessWidget {
  const ComposeToolbar({
    super.key,
    required this.rule,
    required this.hasBallot,
    required this.hasWarning,
    required this.canAddPart,
    required this.onAddPart,
    required this.onPickRule,
    required this.onToggleWarning,
    required this.onAddBallot,
  });

  final ReplyRule rule;
  final bool hasBallot;
  final bool hasWarning;
  final bool canAddPart;
  final VoidCallback onAddPart;
  final VoidCallback onPickRule;
  final VoidCallback onToggleWarning;
  final VoidCallback onAddBallot;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Add another note',
              onPressed: canAddPart ? onAddPart : null,
              icon: const Icon(Icons.playlist_add_rounded),
            ),
            IconButton(
              tooltip: 'Add poll',
              onPressed: hasBallot ? null : onAddBallot,
              icon: const Icon(Icons.poll_outlined),
            ),
            IconButton(
              tooltip: hasWarning ? 'Remove cover' : 'Cover the text',
              isSelected: hasWarning,
              onPressed: onToggleWarning,
              icon: const Icon(Icons.visibility_off_outlined),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onPickRule,
                  icon: const Icon(Icons.mark_chat_read_outlined, size: 18),
                  label: Text(
                    rule == ReplyRule.everyone
                        ? 'Everyone replies'
                        : rule.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
