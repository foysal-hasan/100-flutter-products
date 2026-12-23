import 'package:chatterbox/core/core.dart';

import '../../domain/conversation.dart';
import '../../domain/message.dart';
import '../cubits/chat_settings_cubit.dart';
import '../cubits/messenger_cubit.dart';
import 'bubble_content.dart';
import 'chat_avatar.dart';
import 'chat_row.dart';
import 'message_actions.dart';
import 'names.dart';
import 'reaction_icon.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.chat,
    required this.message,
    required this.isFirstOfRun,
    required this.onReply,
    required this.onEdit,
    this.isHighlighted = false,
  });

  final Conversation chat;
  final Message message;

  /// Starts a run of messages by the same author.
  final bool isFirstOfRun;
  final bool isHighlighted;
  final VoidCallback onReply;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) return _SystemLine(message.text);
    final mine = message.isMine;
    final showsPerson = chat.isGroup && !mine;
    return Padding(
      padding: EdgeInsets.only(top: isFirstOfRun ? 10 : 3),
      child: Row(
        mainAxisAlignment: mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showsPerson)
            SizedBox(
              width: 40,
              child: isFirstOfRun
                  ? Align(
                      alignment: Alignment.topLeft,
                      child: PersonAvatar(message.authorId, size: 32),
                    )
                  : null,
            ),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Column(
                crossAxisAlignment: mine
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  _Body(this),
                  if (message.reactions.isNotEmpty) _Reactions(message),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.bubble);

  final MessageBubble bubble;

  @override
  Widget build(BuildContext context) {
    final MessageBubble(:chat, :message, :isFirstOfRun) = bubble;
    final mine = message.isMine;
    final ink = mine ? context.colors.onPrimary : context.colors.onSurface;
    final settings = context.watch<ChatSettingsCubit>().state;
    const round = Radius.circular(18);
    const tight = Radius.circular(5);
    return GestureDetector(
      onLongPress: () => showMessageActions(
        context,
        chat: chat,
        message: message,
        onReply: bubble.onReply,
        onEdit: bubble.onEdit,
      ),
      onDoubleTap: message.isDeleted
          ? null
          : () => context.read<MessengerCubit>().react(
              chat.id,
              message.id,
              settings.quickReaction,
            ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 7),
        decoration: BoxDecoration(
          color: mine
              ? context.colors.primary
              : context.colors.surfaceContainerLowest,
          border: bubble.isHighlighted
              ? Border.all(color: context.colors.tertiary, width: 2)
              : null,
          borderRadius: BorderRadius.only(
            topLeft: !mine && isFirstOfRun ? tight : round,
            topRight: mine && isFirstOfRun ? tight : round,
            bottomLeft: round,
            bottomRight: round,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            if (chat.isGroup && !mine && isFirstOfRun)
              Text(
                context.nameOf(message.authorId),
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            if (message.isForwarded)
              Text(
                'Forwarded',
                style: context.text.labelSmall?.copyWith(
                  color: ink.withValues(alpha: 0.75),
                ),
              ),
            if (message.replyToId != null)
              QuoteView(message: chat.messageById(message.replyToId), ink: ink),
            if (message.attachment case final file?)
              AttachmentView(attachment: file, ink: ink),
            if (message.poll != null)
              PollView(chatId: chat.id, message: message, ink: ink),
            if (message.isDeleted)
              Text(
                mine ? 'You deleted this message' : 'Message deleted',
                style: context.text.bodyMedium?.copyWith(
                  color: ink.withValues(alpha: 0.75),
                ),
              )
            else if (message.text.isNotEmpty)
              _RichText(
                message.text,
                style: TextStyle(
                  color: ink,
                  fontSize: settings.bubbleText.size,
                  height: 1.35,
                ),
              ),
            _Footer(message: message, ink: ink),
          ],
        ),
      ),
    );
  }
}

/// Text with @mentions set in bold.
class _RichText extends StatelessWidget {
  const _RichText(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    var from = 0;
    for (final match in RegExp(r'@[A-Za-z]+').allMatches(text)) {
      spans
        ..add(TextSpan(text: text.substring(from, match.start)))
        ..add(
          TextSpan(
            text: match.group(0),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
      from = match.end;
    }
    spans.add(TextSpan(text: text.substring(from)));
    return Text.rich(TextSpan(children: spans), style: style);
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.message, required this.ink});

  final Message message;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final soft = ink.withValues(alpha: 0.72);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        if (message.isStarred)
          Icon(
            Icons.star_rounded,
            semanticLabel: 'Starred',
            size: 14,
            color: soft,
          ),
        if (message.expiresAt != null)
          Icon(
            Icons.timer_outlined,
            semanticLabel: 'Disappearing',
            size: 13,
            color: soft,
          ),
        Text(
          '${message.editedAt == null ? '' : 'Edited '}'
          '${Fmt.time(message.sentAt)}',
          style: context.text.labelSmall?.copyWith(color: soft),
        ),
        if (message.isMine && !message.isDeleted)
          ReceiptIcon(
            message.status,
            color: soft,
            readColor: Color.lerp(context.colors.tertiary, ink, 0.5),
          ),
      ],
    );
  }
}

class _Reactions extends StatelessWidget {
  const _Reactions(this.message);

  final Message message;

  @override
  Widget build(BuildContext context) {
    final kinds = message.reactions.values.toSet();
    final count = message.reactions.length;
    return Transform.translate(
      offset: const Offset(0, -5),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest,
          border: Border.all(color: context.colors.outlineVariant),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 3,
          children: [
            for (final kind in kinds) ReactionIcon(kind, size: 15),
            if (count > 1) Text('$count', style: context.text.labelMedium),
          ],
        ),
      ),
    );
  }
}

class _SystemLine extends StatelessWidget {
  const _SystemLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 24),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: context.text.bodySmall?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}
