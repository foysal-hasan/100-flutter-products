import 'package:flutter/services.dart';
import 'package:chatterbox/core/core.dart';

import '../../domain/conversation.dart';
import '../../domain/contact.dart';
import '../../domain/message.dart';
import '../cubits/messenger_cubit.dart';
import '../pages/forward_page.dart';
import '../pages/message_info_page.dart';
import '../safety/report_page.dart';
import '../safety/undo_toast.dart';
import 'names.dart';
import 'reaction_icon.dart';

/// Everything that can be done with one message, limited to what is allowed.
Future<void> showMessageActions(
  BuildContext context, {
  required Conversation chat,
  required Message message,
  required VoidCallback onReply,
  required VoidCallback onEdit,
}) async {
  final cubit = context.read<MessengerCubit>();
  final now = DateTime.now();
  final messenger = ScaffoldMessenger.of(context);
  final live = !message.isDeleted;
  final writable = cubit.canWrite(chat);
  final author = context.nameOf(message.authorId);

  final actions = <(IconData, String, VoidCallback)>[
    if (live && writable) (Icons.reply_rounded, 'Reply', onReply),
    if (message.canForward)
      (
        Icons.shortcut_rounded,
        'Forward',
        () => context.push<void>(ForwardPage(message: message)),
      ),
    if (live && message.text.isNotEmpty)
      (
        Icons.copy_rounded,
        'Copy text',
        () {
          Clipboard.setData(ClipboardData(text: message.text));
          context.toast('Copied');
        },
      ),
    if (message.canEdit(now) && writable) (Icons.edit_outlined, 'Edit', onEdit),
    if (live)
      (
        message.isStarred ? Icons.star_rounded : Icons.star_outline_rounded,
        message.isStarred ? 'Remove star' : 'Star',
        () => cubit.toggleStar(chat.id, message.id),
      ),
    if (live && (!chat.isGroup || chat.isAdmin))
      (
        Icons.push_pin_outlined,
        chat.pinnedMessageId == message.id
            ? 'Unpin from chat'
            : 'Pin in this chat',
        () => cubit.togglePinnedMessage(chat.id, message.id),
      ),
    if (live)
      (
        Icons.info_outline_rounded,
        'Info',
        () => context.push<void>(
          MessageInfoPage(chatId: chat.id, messageId: message.id),
        ),
      ),
    if (!message.isMine && live)
      (
        Icons.flag_outlined,
        'Report',
        () => context.push<void>(
          ReportPage(
            targetId: message.id,
            targetName: author,
            quote: message.preview,
            blockId: message.authorId,
            blockName: author,
          ),
        ),
      ),
    (
      Icons.delete_outline_rounded,
      'Delete for me',
      () {
        cubit.deleteForMe(chat.id, message.id);
        showUndo(
          messenger,
          'Message deleted for you',
          () => cubit.restore(chat.id, message),
        );
      },
    ),
    if (message.canUnsend(now))
      (
        Icons.delete_forever_outlined,
        'Delete for everyone',
        () => cubit.unsend(chat.id, message.id),
      ),
  ];

  final run = await context.sheet<VoidCallback>(
    (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (live && writable) ...[
          ReactionPicker(
            selected: message.reactions[me],
            onSelected: (reaction) =>
                sheet.pop(() => cubit.react(chat.id, message.id, reaction)),
          ),
          const SizedBox(height: 8),
        ],
        for (final (icon, label, action) in actions)
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: Icon(icon),
            title: Text(label, style: sheet.text.bodyLarge),
            onTap: () => sheet.pop(action),
          ),
      ],
    ),
  );
  if (context.mounted) run?.call();
}
