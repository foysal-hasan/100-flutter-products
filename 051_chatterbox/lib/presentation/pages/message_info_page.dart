import 'package:chatterbox/core/core.dart';

import '../../domain/message.dart';
import '../cubits/messenger_cubit.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/chat_row.dart';
import '../widgets/names.dart';
import '../widgets/reaction_icon.dart';

/// Delivery, timing and per-person reactions of one message.
class MessageInfoPage extends StatelessWidget {
  const MessageInfoPage({
    super.key,
    required this.chatId,
    required this.messageId,
  });

  final String chatId;
  final String messageId;

  @override
  Widget build(BuildContext context) {
    final message = context.select(
      (MessengerCubit c) => c.byId(chatId)?.messageById(messageId),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Message info')),
      body: message == null
          ? const EmptyState(
              icon: Icons.delete_outline_rounded,
              title: 'This message was deleted',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Text(
                        context.nameOf(message.authorId),
                        style: context.text.labelLarge?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                      Text(message.preview, style: context.text.bodyLarge),
                    ],
                  ),
                ),
                SettingsSection(
                  title: 'Details',
                  children: [
                    _Row('Sent', _full(message.sentAt)),
                    if (message.editedAt case final at?)
                      _Row('Edited', _full(at)),
                    if (message.expiresAt case final at?)
                      _Row('Disappears', _full(at)),
                    if (message.isMine)
                      ListTile(
                        title: const Text('Status'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 6,
                          children: [
                            Text(switch (message.status) {
                              ReceiptStatus.sent => 'Sent',
                              ReceiptStatus.delivered => 'Delivered',
                              ReceiptStatus.read => 'Read',
                            }),
                            ReceiptIcon(
                              message.status,
                              color: context.colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                if (message.reactions.isNotEmpty)
                  SettingsSection(
                    title: 'Reactions',
                    children: [
                      for (final MapEntry(key: id, value: reaction)
                          in message.reactions.entries)
                        ListTile(
                          leading: id == 'me'
                              ? Avatar(context.myName, size: 40)
                              : PersonAvatar(id, size: 40),
                          title: Text(context.nameOf(id)),
                          trailing: ReactionIcon(reaction),
                        ),
                    ],
                  ),
              ],
            ),
    );
  }

  static String _full(DateTime at) => Fmt.pattern('EEE d MMM, HH:mm', at);
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    trailing: Text(value, style: context.text.bodyMedium),
  );
}
