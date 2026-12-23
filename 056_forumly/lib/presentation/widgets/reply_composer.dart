import 'package:forumly/core/core.dart';

/// Docked input for writing or editing a reply. Give it a new key to load
/// another [initialText].
class ReplyComposer extends StatefulWidget {
  const ReplyComposer({
    super.key,
    required this.onSend,
    required this.onCancel,
    this.initialText,
    this.banner,
  });

  final String? initialText;

  /// Says what the text will answer or replace. Also focuses the field.
  final String? banner;
  final ValueChanged<String> onSend;
  final VoidCallback onCancel;

  @override
  State<ReplyComposer> createState() => _ReplyComposerState();
}

class _ReplyComposerState extends State<ReplyComposer> {
  late final _input = TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final body = _input.text.trim();
    _input.clear();
    FocusScope.of(context).unfocus();
    widget.onSend(body);
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.banner != null)
              Row(
                children: [
                  Icon(
                    Icons.reply_rounded,
                    size: 16,
                    color: context.colors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.banner!,
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cancel',
                    visualDensity: VisualDensity.compact,
                    onPressed: widget.onCancel,
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    autofocus: widget.banner != null,
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(hintText: 'Add a reply'),
                  ),
                ),
                const SizedBox(width: 4),
                ValueListenableBuilder(
                  valueListenable: _input,
                  builder: (context, value, _) => IconButton(
                    tooltip: 'Send reply',
                    onPressed: value.text.trim().isEmpty ? null : _send,
                    color: context.colors.primary,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Takes the place of the composer when a thread is closed.
class ClosedBar extends StatelessWidget {
  const ClosedBar(this.reason, {super.key});

  final String reason;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.onSurface.withValues(alpha: 0.05),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_rounded, size: 18),
            const SizedBox(width: Gap.sm),
            Flexible(child: Text(reason)),
          ],
        ),
      ),
    ),
  );
}
