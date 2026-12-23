import 'package:chatterbox/core/core.dart';

import '../../domain/message.dart';
import '../cubits/messenger_cubit.dart';
import 'attach_sheet.dart';
import 'names.dart';

/// Text input with reply and edit modes, attachments and drafts.
class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.chatId,
    required this.replyTo,
    required this.editing,
    required this.onDone,
  });

  final String chatId;
  final Message? replyTo;
  final Message? editing;

  /// Clears reply or edit mode.
  final VoidCallback onDone;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  late final MessengerCubit _cubit = context.read<MessengerCubit>();
  late final _input = TextEditingController(
    text: _cubit.byId(widget.chatId)?.draft,
  );
  final _focus = FocusNode();

  @override
  void didUpdateWidget(Composer old) {
    super.didUpdateWidget(old);
    if (widget.editing != old.editing) {
      _input.text = widget.editing?.text ?? '';
    }
    if ((widget.editing != null && old.editing == null) ||
        (widget.replyTo != null && old.replyTo == null)) {
      _focus.requestFocus();
    }
  }

  @override
  void dispose() {
    if (widget.editing == null) {
      final (id, text) = (widget.chatId, _input.text);
      // The tree is locked during dispose, so the draft is stored right after.
      Future.microtask(() {
        if (!_cubit.isClosed) _cubit.saveDraft(id, text);
      });
    }
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    if (_input.text.trim().isEmpty) return;
    if (widget.editing case final target?) {
      _cubit.edit(widget.chatId, target.id, _input.text);
    } else {
      _cubit.send(
        widget.chatId,
        text: _input.text,
        replyToId: widget.replyTo?.id,
      );
    }
    _input.clear();
    widget.onDone();
  }

  Future<void> _attach() async {
    final sentText = await showAttachSheet(
      context,
      chatId: widget.chatId,
      text: _input.text,
    );
    if (sentText && mounted) _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.editing ?? widget.replyTo;
    return Material(
      color: context.colors.surfaceContainerLowest,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            if (target != null)
              _ModeBar(
                label: widget.editing != null
                    ? 'Editing message'
                    : 'Reply to ${context.nameOf(target.authorId)}',
                preview: target.preview,
                onCancel: () {
                  if (widget.editing != null) _input.clear();
                  widget.onDone();
                },
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 10, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: 'Attach or schedule',
                    onPressed: widget.editing == null ? _attach : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _input,
                      focusNode: _focus,
                      minLines: 1,
                      maxLines: 5,
                      maxLength: Message.maxLength,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Message',
                        counterText: '',
                        isDense: true,
                        fillColor: context.colors.surface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ListenableBuilder(
                    listenable: _input,
                    builder: (context, _) => IconButton.filled(
                      tooltip: widget.editing == null ? 'Send' : 'Save edit',
                      onPressed: _input.text.trim().isEmpty ? null : _submit,
                      icon: Icon(
                        widget.editing == null
                            ? Icons.arrow_upward_rounded
                            : Icons.check_rounded,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeBar extends StatelessWidget {
  const _ModeBar({
    required this.label,
    required this.preview,
    required this.onCancel,
  });

  final String label;
  final String preview;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
    child: Row(
      children: [
        Icon(Icons.reply_rounded, color: context.colors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.primary,
                ),
              ),
              Text(
                preview,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Cancel',
          onPressed: onCancel,
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    ),
  );
}
