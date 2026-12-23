import 'package:hirely/core/core.dart';

import '../../domain/conversation.dart';
import '../widgets/blocks.dart';
import 'chat_page.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  var _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Messages')),
    body: CollectionView<Conversation>(
      empty: const EmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'No messages yet',
        message: 'Recruiters write to you here after you apply.',
      ),
      builder: (context, items) {
        final shown =
            items
                .where(
                  (c) => '${c.person} ${c.title}'.toLowerCase().contains(
                    _query.toLowerCase(),
                  ),
                )
                .toList()
              ..sort(
                (a, b) => (b.last?.at ?? DateTime(0)).compareTo(
                  a.last?.at ?? DateTime(0),
                ),
              );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            SearchField(
              hint: 'Person or company',
              onChanged: (q) => setState(() => _query = q.trim()),
            ),
            const SizedBox(height: 14),
            if (shown.isEmpty)
              const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Nobody found',
              )
            else
              RowGroup(
                children: [
                  for (final c in shown)
                    InfoTile(
                      leading: Avatar(c.person),
                      title: c.person,
                      subtitle:
                          '${c.last?.mine ?? false ? 'You: ' : ''}${c.last?.text ?? c.title}',
                      trailing: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: 6,
                        children: [
                          if (c.last != null)
                            Text(
                              Fmt.ago(c.last!.at),
                              style: context.text.labelSmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          if (c.unread > 0) Badge.count(count: c.unread),
                        ],
                      ),
                      onTap: () =>
                          context.push<void>(ChatPage(conversationId: c.id)),
                    ),
                ],
              ),
          ],
        );
      },
    ),
  );
}
