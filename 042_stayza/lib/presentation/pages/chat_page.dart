import 'package:stayza/core/core.dart';

import '../../domain/conversation.dart';
import '../../domain/listing.dart';
import '../stay_context.dart';
import 'listing_page.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.conversationId});

  final String conversationId;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  static const _questions = [
    'When can I check in?',
    'Is parking included?',
    'Can I bring a dog?',
    'What if I cancel?',
  ];

  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<ConversationCubit>();
      final chat = cubit.byId(widget.conversationId);
      if (chat != null && chat.unread > 0) cubit.update(chat.asRead);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send(Listing home, String text) {
    context.sendMessage(widget.conversationId, home, text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.select(
      (ConversationCubit c) => c.byId(widget.conversationId),
    );
    final home = chat == null ? null : context.watchListing(chat.listingId);
    if (chat == null || home == null) return const Scaffold();
    final messages = chat.messages.reversed.toList();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: InkWell(
          onTap: () => context.push<void>(ListingPage(listingId: home.id)),
          child: Row(
            children: [
              Avatar(home.host, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(home.host, style: context.text.titleMedium),
                    Text(
                      home.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: messages.isEmpty
                  ? const EmptyState(
                      icon: Icons.waving_hand_outlined,
                      title: 'Ask before you book',
                      message: 'Common questions are answered instantly.',
                    )
                  : ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(20),
                      itemCount: messages.length,
                      itemBuilder: (_, i) => _Bubble(messages[i]),
                    ),
            ),
            ActionRow(questions: _questions, onSelected: (q) => _send(home, q)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('messageText'),
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (text) => _send(home, text),
                      decoration: InputDecoration(
                        hintText: 'Write to ${home.host.split(' ').first}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(
                    tooltip: 'Send',
                    onPressed: () => _send(home, _text.text),
                    icon: const Icon(Icons.arrow_upward_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tappable common questions.
class ActionRow extends StatelessWidget {
  const ActionRow({
    super.key,
    required this.questions,
    required this.onSelected,
  });

  final List<String> questions;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      spacing: 8,
      children: [
        for (final q in questions)
          ActionChip(label: Text(q), onPressed: () => onSelected(q)),
      ],
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.message);

  final Message message;

  @override
  Widget build(BuildContext context) {
    final isMine = !message.fromHost;
    final tone = isMine ? context.colors.onPrimary : context.colors.onSurface;
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isMine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.74,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              color: isMine
                  ? context.colors.primary
                  : context.colors.onSurface.withValues(alpha: 0.07),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isMine ? 20 : 5),
                bottomRight: Radius.circular(isMine ? 5 : 20),
              ),
            ),
            child: Text(
              message.text,
              style: context.text.bodyLarge?.copyWith(color: tone),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 14),
            child: Text(
              message.isAutomatic
                  ? 'Instant answer from the listing'
                  : '${Fmt.dayMonth(message.at)}, ${Fmt.time(message.at)}',
              style: context.text.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
