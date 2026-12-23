import 'package:stayza/core/core.dart';

import '../../domain/conversation.dart';
import '../stay_context.dart';
import '../widgets/home_art.dart';
import 'chat_page.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Messages')),
    body: CollectionView<Conversation>(
      empty: const EmptyState(
        icon: Icons.forum_outlined,
        title: 'No messages yet',
        message: 'Ask a host anything from the page of their home.',
      ),
      builder: (context, chats) {
        final homes = context.watch<ListingCubit>();
        final needle = _search.text.trim().toLowerCase();
        final shown =
            chats.where((c) {
              final home = homes.byId(c.listingId);
              return home != null &&
                  '${home.host} ${home.title} ${home.city}'
                      .toLowerCase()
                      .contains(needle);
            }).toList()..sort(
              (a, b) => (b.last?.at ?? DateTime.now()).compareTo(
                a.last?.at ?? DateTime.now(),
              ),
            );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            SearchField(
              controller: _search,
              hint: 'Host, home or city',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No conversations found',
                actionLabel: 'Clear search',
                onAction: () => setState(_search.clear),
              ),
            for (final chat in shown) _ChatRow(chat),
          ],
        );
      },
    ),
  );
}

class _ChatRow extends StatelessWidget {
  const _ChatRow(this.chat);

  final Conversation chat;

  @override
  Widget build(BuildContext context) {
    final home = context.watchListing(chat.listingId);
    if (home == null) return const SizedBox.shrink();
    final last = chat.last;
    final isUnread = chat.unread > 0;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push<void>(ChatPage(conversationId: chat.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 60,
              child: Stack(
                children: [
                  SizedBox.square(
                    dimension: 54,
                    child: HomeArt(home, radius: 14),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Avatar(home.host, size: 28),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          home.host,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall,
                        ),
                      ),
                      if (last != null)
                        Text(
                          Fmt.ago(last.at),
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                  Text(
                    home.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    last == null
                        ? 'Say hello'
                        : '${last.fromHost ? '' : 'You: '}${last.text}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      fontWeight: isUnread ? FontWeight.w700 : null,
                    ),
                  ),
                ],
              ),
            ),
            if (isUnread)
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: CircleAvatar(
                  radius: 5,
                  backgroundColor: context.colors.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
