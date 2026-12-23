import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/conversation.dart';
import '../../domain/message.dart';
import '../cubits/messenger_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/composer.dart';
import '../widgets/conversation_notice.dart';
import '../widgets/conversation_parts.dart';
import '../widgets/message_bubble.dart';
import '../widgets/names.dart';
import 'chat_info_page.dart';
import 'search_page.dart';

class ConversationPage extends StatefulWidget {
  const ConversationPage({super.key, required this.id, this.focusMessageId});

  final String id;

  /// Message to scroll to and highlight.
  final String? focusMessageId;

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final _scroll = ScrollController();
  final _focusKey = GlobalKey();
  late String? _focusId = widget.focusMessageId;
  Message? _replyTo;
  Message? _editing;

  @override
  void initState() {
    super.initState();
    context.read<MessengerCubit>().markRead(widget.id);
    if (_focusId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Scrolls back page by page until the focused message is built.
  Future<void> _reveal() async {
    for (var step = 0; step < 60 && mounted && _scroll.hasClients; step++) {
      final target = _focusKey.currentContext;
      if (target != null && target.mounted) {
        await Scrollable.ensureVisible(
          target,
          alignment: 0.5,
          duration: const Duration(milliseconds: 250),
        );
        return;
      }
      final position = _scroll.position;
      if (step > 0 && position.pixels >= position.maxScrollExtent) return;
      _scroll.jumpTo(
        (position.pixels + position.viewportDimension * 0.8).clamp(
          0,
          position.maxScrollExtent,
        ),
      );
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  void _focusOn(String messageId) {
    _scroll.jumpTo(0);
    setState(() => _focusId = messageId);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  @override
  Widget build(BuildContext context) {
    context.watch<SafetyCubit>();
    context.watch<CollectionCubit<Contact>>();
    return BlocConsumer<MessengerCubit, CollectionState<Conversation>>(
      listener: (context, _) =>
          context.read<MessengerCubit>().markRead(widget.id),
      builder: (context, state) {
        final cubit = context.read<MessengerCubit>();
        final chat = cubit.byId(widget.id);
        if (chat == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.forum_outlined,
              title: 'This chat is no longer here',
            ),
          );
        }
        final messages = context.visibleIn(chat).reversed.toList();
        final pinned = messages
            .where((m) => m.id == chat.pinnedMessageId)
            .firstOrNull;
        return Scaffold(
          backgroundColor: Color.lerp(
            context.colors.surface,
            context.colors.primary,
            0.07,
          ),
          appBar: _ChatBar(chat),
          body: Column(
            children: [
              if (pinned != null)
                PinnedBanner(message: pinned, onTap: () => _focusOn(pinned.id)),
              Expanded(
                child: messages.isEmpty
                    ? EmptyState(
                        icon: Icons.waving_hand_outlined,
                        title: 'Say hello to ${context.titleOf(chat)}',
                        message: chat.disappearAfter == null
                            ? null
                            : 'Messages here disappear after a while.',
                      )
                    : ListView.builder(
                        controller: _scroll,
                        reverse: true,
                        padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                        itemCount: messages.length,
                        itemBuilder: (context, i) {
                          final message = messages[i];
                          final before = messages.elementAtOrNull(i + 1);
                          final newDay =
                              before == null ||
                              !before.sentAt.isSameDay(message.sentAt);
                          return Column(
                            key: message.id == _focusId ? _focusKey : null,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (newDay) DayLabel(message.sentAt),
                              MessageBubble(
                                chat: chat,
                                message: message,
                                isHighlighted: message.id == _focusId,
                                isFirstOfRun:
                                    newDay ||
                                    before.isSystem ||
                                    before.authorId != message.authorId,
                                onReply: () => setState(() {
                                  _editing = null;
                                  _replyTo = message;
                                }),
                                onEdit: () => setState(() {
                                  _replyTo = null;
                                  _editing = message;
                                }),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              if (cubit.canWrite(chat))
                Composer(
                  chatId: chat.id,
                  replyTo: _replyTo,
                  editing: _editing,
                  onDone: () => setState(() {
                    _replyTo = null;
                    _editing = null;
                  }),
                )
              else
                ConversationNotice(chat: chat),
            ],
          ),
        );
      },
    );
  }
}

class _ChatBar extends StatelessWidget implements PreferredSizeWidget {
  const _ChatBar(this.chat);

  final Conversation chat;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final typing = chat.typingId;
    final contact = chat.isGroup
        ? null
        : context.contactOf(chat.memberIds.first);
    final status = typing != null
        ? '${context.nameOf(typing).split(' ').first} is typing'
        : chat.isGroup
        ? '${chat.memberIds.length + (chat.hasLeft ? 0 : 1)} members'
        : contact == null
        ? ''
        : presenceOf(contact);
    return AppBar(
      backgroundColor: context.colors.surfaceContainerLowest,
      titleSpacing: 0,
      title: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push<void>(ChatInfoPage(id: chat.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              ChatAvatar(chat, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.titleOf(chat),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    Text(
                      status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: typing != null
                            ? context.colors.primary
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'Search in chat',
          onPressed: () => context.push<void>(SearchPage(chatId: chat.id)),
          icon: const Icon(Icons.search_rounded),
        ),
        IconButton(
          tooltip: 'Chat info',
          onPressed: () => context.push<void>(ChatInfoPage(id: chat.id)),
          icon: const Icon(Icons.info_outline_rounded),
        ),
      ],
    );
  }
}
