import 'package:chatterbox/core/core.dart';

import '../../domain/inbox.dart';
import '../pages/conversation_page.dart';
import 'chat_avatar.dart';
import 'names.dart';

/// A found message that opens its chat at the right place.
class MessageHitTile extends StatelessWidget {
  const MessageHitTile(
    this.hit, {
    super.key,
    required this.title,
    this.onLongPress,
  });

  final MessageHit hit;
  final String title;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
    leading: ChatAvatar(hit.chat, size: 44),
    title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      '${context.nameOf(hit.message.authorId).split(' ').first}: '
      '${hit.message.preview}',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: Text(
      shortWhen(hit.message.sentAt),
      style: context.text.labelSmall,
    ),
    onLongPress: onLongPress,
    onTap: () => context.push<void>(
      ConversationPage(id: hit.chat.id, focusMessageId: hit.message.id),
    ),
  );
}
