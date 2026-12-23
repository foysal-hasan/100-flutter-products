import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/conversation.dart';
import '../cubits/chat_settings_cubit.dart';
import '../cubits/messenger_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/chat_row.dart';
import '../widgets/names.dart';
import 'chat_list_page.dart';
import 'new_chat_page.dart';
import 'search_page.dart';

enum _Filter {
  all('All'),
  unread('Unread'),
  people('People'),
  groups('Groups');

  const _Filter(this.label);

  final String label;

  bool accepts(Conversation c) => switch (this) {
    _Filter.all => true,
    _Filter.unread => c.needsAttention,
    _Filter.people => !c.isGroup,
    _Filter.groups => c.isGroup,
  };
}

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  var _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    context
      ..watch<CollectionCubit<Contact>>()
      ..watch<SafetyCubit>();
    final showsRequests = context.select(
      (ChatSettingsCubit c) => c.state.allowsRequests,
    );
    return Scaffold(
      backgroundColor: context.colors.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: context.colors.surfaceContainerLowest,
        title: const Text('Chatterbox'),
        actions: [
          IconButton(
            tooltip: 'Search messages',
            onPressed: () => context.push<void>(const SearchPage()),
            icon: const Icon(Icons.search_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'new_chat',
        tooltip: 'New chat',
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.onPrimary,
        onPressed: () => context.push<void>(const NewChatPage()),
        child: const Icon(Icons.edit_rounded),
      ),
      body: CollectionStates(
        builder: (context, all) {
          final active = all.where((c) => !c.isArchived && !c.isRequest);
          final chats = sortConversations(active.where(_filter.accepts));
          final requests = showsRequests
              ? all
                    .where(
                      (c) =>
                          c.isRequest &&
                          !context.read<SafetyCubit>().isBlocked(
                            c.memberIds.first,
                          ),
                    )
                    .toList()
              : const <Conversation>[];
          final archived = all.where((c) => c.isArchived).toList();
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              ChoiceChips<_Filter>(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                values: _Filter.values,
                selected: _filter,
                labelOf: (f) => f.label,
                onSelected: (f) => setState(() => _filter = f),
              ),
              if (_filter == _Filter.all && requests.isNotEmpty)
                _LinkRow(
                  icon: Icons.mark_email_unread_outlined,
                  title: 'Message requests',
                  detail: [
                    for (final r in requests) context.titleOf(r),
                  ].join(', '),
                  count: requests.length,
                  onTap: () => context.push<void>(
                    const ChatListPage(kind: ChatListKind.requests),
                  ),
                ),
              if (chats.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: _filter == _Filter.all
                      ? EmptyState(
                          icon: Icons.forum_outlined,
                          title: 'No chats yet',
                          message: 'Pick someone and say hello.',
                          actionLabel: 'New chat',
                          onAction: () =>
                              context.push<void>(const NewChatPage()),
                        )
                      : EmptyState(
                          icon: Icons.done_all_rounded,
                          title: _filter == _Filter.unread
                              ? 'All caught up'
                              : 'Nothing here',
                          actionLabel: 'Show all chats',
                          onAction: () => setState(() => _filter = _Filter.all),
                        ),
                ),
              for (final chat in chats) ChatRow(chat),
              if (_filter == _Filter.all && archived.isNotEmpty)
                _LinkRow(
                  icon: Icons.archive_outlined,
                  title: 'Archived',
                  detail: [
                    for (final c in archived) context.titleOf(c),
                  ].join(', '),
                  onTap: () => context.push<void>(
                    const ChatListPage(kind: ChatListKind.archived),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Loading and failure states of the conversation list.
class CollectionStates extends StatelessWidget {
  const CollectionStates({super.key, required this.builder});

  final Widget Function(BuildContext context, List<Conversation> chats) builder;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MessengerCubit, CollectionState<Conversation>>(
        builder: (context, state) => switch (state.status) {
          LoadStatus.loading when state.items.isEmpty => const Center(
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          LoadStatus.failure when state.items.isEmpty => EmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load',
            message: state.error,
            actionLabel: 'Try again',
            onAction: context.read<MessengerCubit>().load,
          ),
          _ => builder(context, state.items),
        },
      );
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
    this.count = 0,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: context.colors.primary.withValues(alpha: 0.10),
            child: Icon(icon, color: context.colors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(title, style: context.text.titleMedium),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (count > 0)
            Badge(
              label: Text('$count'),
              backgroundColor: context.colors.primary,
              textColor: context.colors.onPrimary,
            ),
        ],
      ),
    ),
  );
}
