import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/conversation.dart';
import '../safety/safety_cubit.dart';
import '../widgets/chat_row.dart';
import 'chats_page.dart';

enum ChatListKind {
  archived(
    'Archived',
    'New messages move a chat back to the main list.',
    'No archived chats',
  ),
  requests(
    'Message requests',
    'People outside your contacts. They cannot tell whether you read them.',
    'No requests',
  );

  const ChatListKind(this.title, this.hint, this.empty);

  final String title;
  final String hint;
  final String empty;
}

/// Chats kept out of the main list.
class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key, required this.kind});

  final ChatListKind kind;

  @override
  Widget build(BuildContext context) {
    final safety = context.watch<SafetyCubit>();
    context.watch<CollectionCubit<Contact>>();
    return Scaffold(
      backgroundColor: context.colors.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: context.colors.surfaceContainerLowest,
        title: Text(kind.title),
      ),
      body: CollectionStates(
        builder: (context, all) {
          final chats = sortConversations(
            all.where(
              (c) => switch (kind) {
                ChatListKind.archived => c.isArchived,
                ChatListKind.requests =>
                  c.isRequest && !safety.isBlocked(c.memberIds.first),
              },
            ),
          );
          if (chats.isEmpty) {
            return EmptyState(
              icon: Icons.inbox_outlined,
              title: kind.empty,
              message: kind.hint,
            );
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  kind.hint,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              for (final chat in chats) ChatRow(chat),
            ],
          );
        },
      ),
    );
  }
}
