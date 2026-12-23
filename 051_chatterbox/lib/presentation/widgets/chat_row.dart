import 'package:chatterbox/core/core.dart';

import '../../domain/conversation.dart';
import '../../domain/message.dart';
import '../cubits/messenger_cubit.dart';
import '../pages/conversation_page.dart';
import '../safety/safety_actions.dart';
import '../safety/safety_cubit.dart';
import '../safety/undo_toast.dart';
import 'chat_avatar.dart';
import 'names.dart';

/// One conversation in a list. Swipe to archive, long-press for more.
class ChatRow extends StatelessWidget {
  const ChatRow(this.chat, {super.key});

  final Conversation chat;

  void _archive(BuildContext context) {
    final cubit = context.read<MessengerCubit>();
    final wasPinned = chat.isPinned;
    cubit.setArchived(chat.id, value: !chat.isArchived);
    showUndo(
      ScaffoldMessenger.of(context),
      chat.isArchived ? 'Moved to chats' : 'Chat archived',
      () {
        cubit.setArchived(chat.id, value: chat.isArchived);
        if (wasPinned) cubit.togglePin(chat.id);
      },
    );
  }

  Future<void> _delete(BuildContext context) async {
    final cubit = context.read<MessengerCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await context.confirm(
      title: 'Delete chat?',
      message: 'It is removed from your devices. Others keep their copy.',
      action: 'Delete',
    );
    if (!confirmed) return;
    await cubit.remove(chat.id);
    showUndo(messenger, 'Chat deleted', () => cubit.add(chat));
  }

  Future<void> _actions(BuildContext context) async {
    final cubit = context.read<MessengerCubit>();
    final safety = context.read<SafetyCubit>();
    final muted = safety.isMuted(chat.id);
    final title = context.titleOf(chat);
    final action = await context.sheet<VoidCallback>(
      (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: sheet.text.titleLarge),
          const SizedBox(height: 8),
          for (final (icon, label, run) in <(IconData, String, VoidCallback)>[
            if (!chat.isArchived)
              (
                Icons.push_pin_outlined,
                chat.isPinned ? 'Unpin' : 'Pin to top',
                () => cubit.togglePin(chat.id),
              ),
            (
              Icons.mark_chat_unread_outlined,
              chat.needsAttention ? 'Mark as read' : 'Mark as unread',
              () => cubit.toggleUnread(chat.id),
            ),
            (
              muted
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
              muted ? 'Unmute' : 'Mute',
              () => muted
                  ? safety.unmute(chat.id)
                  : showMuteSheet(context, chat.id, title),
            ),
            (
              Icons.archive_outlined,
              chat.isArchived ? 'Move to chats' : 'Archive',
              () => _archive(context),
            ),
            (
              Icons.delete_outline_rounded,
              'Delete chat',
              () => _delete(context),
            ),
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon),
              title: Text(label),
              onTap: () => sheet.pop(run),
            ),
        ],
      ),
    );
    if (context.mounted) action?.call();
  }

  @override
  Widget build(BuildContext context) => Dismissible(
    key: ValueKey('row_${chat.id}_${chat.isArchived}'),
    direction: DismissDirection.endToStart,
    onDismissed: (_) => _archive(context),
    background: Container(
      color: context.colors.primary,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 28),
      child: Icon(
        chat.isArchived ? Icons.unarchive_outlined : Icons.archive_outlined,
        color: context.colors.onPrimary,
      ),
    ),
    child: InkWell(
      onTap: () => context.push<void>(ConversationPage(id: chat.id)),
      onLongPress: () => _actions(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        child: Row(
          children: [
            ChatAvatar(chat),
            const SizedBox(width: 14),
            Expanded(child: _Summary(chat)),
          ],
        ),
      ),
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary(this.chat);

  final Conversation chat;

  @override
  Widget build(BuildContext context) {
    final last = context.visibleIn(chat).lastOrNull;
    final muted = context.watch<SafetyCubit>().isMuted(chat.id);
    final soft = context.colors.onSurfaceVariant;
    final unread = chat.unread;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      context.titleOf(chat),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                  ),
                  if (muted)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Icon(
                        Icons.notifications_off_outlined,
                        semanticLabel: 'Muted',
                        size: 15,
                        color: soft,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (last != null)
              Text(
                shortWhen(last.sentAt),
                style: context.text.labelSmall?.copyWith(
                  color: chat.needsAttention && !muted
                      ? context.colors.primary
                      : soft,
                ),
              ),
          ],
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            if (last != null && last.isMine && chat.draft.isEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ReceiptIcon(last.status, color: soft),
              ),
            Expanded(
              child: _Preview(chat: chat, last: last),
            ),
            const SizedBox(width: 8),
            if (chat.isPinned)
              Icon(
                Icons.push_pin_rounded,
                semanticLabel: 'Pinned',
                size: 15,
                color: soft,
              ),
            if (chat.needsAttention)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Badge(
                  label: unread == 0 ? null : Text('$unread'),
                  smallSize: 12,
                  backgroundColor: muted ? soft : context.colors.primary,
                  textColor: context.colors.surfaceContainerLowest,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.chat, required this.last});

  final Conversation chat;
  final Message? last;

  @override
  Widget build(BuildContext context) {
    final typing = chat.typingId;
    final last = this.last;
    final (text, color) = typing != null
        ? (
            chat.isGroup
                ? '${context.nameOf(typing).split(' ').first} is typing'
                : 'Typing',
            context.colors.primary,
          )
        : chat.draft.isNotEmpty
        ? ('Draft: ${chat.draft}', context.colors.error)
        : last == null
        ? ('No messages yet', context.colors.onSurfaceVariant)
        : (
            chat.isGroup && !last.isMine && !last.isSystem
                ? '${context.nameOf(last.authorId).split(' ').first}: '
                      '${last.preview}'
                : last.preview,
            chat.needsAttention
                ? context.colors.onSurface
                : context.colors.onSurfaceVariant,
          );
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.text.bodyMedium?.copyWith(
        color: color,
        fontWeight: chat.needsAttention ? FontWeight.w600 : null,
      ),
    );
  }
}

class ReceiptIcon extends StatelessWidget {
  const ReceiptIcon(
    this.status, {
    super.key,
    required this.color,
    this.readColor,
  });

  final ReceiptStatus status;
  final Color color;
  final Color? readColor;

  @override
  Widget build(BuildContext context) => Icon(
    status == ReceiptStatus.sent ? Icons.done_rounded : Icons.done_all_rounded,
    semanticLabel: status.name,
    size: 16,
    color: status == ReceiptStatus.read
        ? readColor ?? context.colors.tertiary
        : color,
  );
}
