import 'package:chatterbox/core/core.dart';

import '../../domain/conversation.dart';
import 'names.dart';

/// Presence-aware avatar of a person, or a stacked pair for groups.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar(this.chat, {super.key, this.size = 52});

  final Conversation chat;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (!chat.isGroup) {
      return PersonAvatar(chat.memberIds.first, size: size);
    }
    final small = size * 0.66;
    final names = [for (final id in chat.memberIds.take(2)) context.nameOf(id)];
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Avatar(names.lastOrNull ?? chat.title, size: small),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLowest,
                shape: BoxShape.circle,
              ),
              child: Avatar(names.firstOrNull ?? chat.title, size: small),
            ),
          ),
        ],
      ),
    );
  }
}

class PersonAvatar extends StatelessWidget {
  const PersonAvatar(this.id, {super.key, this.size = 44});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    final contact = context.contactOf(id);
    final dot = size * 0.26;
    return Stack(
      children: [
        Avatar(contact?.name ?? context.nameOf(id), size: size),
        if (contact?.isOnline ?? false)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: dot,
              height: dot,
              decoration: BoxDecoration(
                color: context.colors.tertiary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.colors.surfaceContainerLowest,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
