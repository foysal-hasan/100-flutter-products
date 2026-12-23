import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/inbox.dart';
import '../cubits/chat_settings_cubit.dart';
import '../cubits/messenger_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/names.dart';
import '../widgets/reaction_icon.dart';
import 'conversation_page.dart';

/// Everything newer counts as unread. Before the first visit that is one day.
DateTime _seenAt(ChatSettings settings) =>
    settings.activitySeenAt ?? DateTime.now().subtract(const Duration(days: 1));

/// Items newer than the last visit, counted for the tab badge.
int unseenActivity(BuildContext context) {
  final seen = _seenAt(context.watch<ChatSettingsCubit>().state);
  return _activity(
    context,
  ).where((i) => i.hit.message.sentAt.isAfter(seen)).length;
}

List<ActivityItem> _activity(BuildContext context) => buildActivity(
  context.watch<MessengerCubit>().items,
  firstName: context.myFirstName,
  now: DateTime.now(),
  blocked: context.watch<SafetyCubit>().isBlocked,
);

/// Mentions, replies and reactions meant for the signed-in user.
class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  ActivityKind? _kind;

  @override
  Widget build(BuildContext context) {
    context.watch<CollectionCubit<Contact>>();
    final settings = context.watch<ChatSettingsCubit>();
    final seen = _seenAt(settings.state);
    final all = _activity(context);
    final items = all.where((i) => _kind == null || i.kind == _kind).toList();
    bool isNew(ActivityItem i) => i.hit.message.sentAt.isAfter(seen);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          TextButton(
            onPressed: all.any(isNew) ? settings.markActivitySeen : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          ChoiceChips<ActivityKind?>(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            values: const [null, ...ActivityKind.values],
            selected: _kind,
            labelOf: (kind) => switch (kind) {
              null => 'All',
              ActivityKind.mention => 'Mentions',
              ActivityKind.reply => 'Replies',
              ActivityKind.reaction => 'Reactions',
            },
            onSelected: (kind) => setState(() => _kind = kind),
          ),
          if (items.isEmpty)
            EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing here yet',
              message: 'Mentions, replies and reactions show up here.',
              actionLabel: _kind == null ? null : 'Show everything',
              onAction: () => setState(() => _kind = null),
            ),
          for (final item in items) _ActivityTile(item, isNew: isNew(item)),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile(this.item, {required this.isNew});

  final ActivityItem item;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final ActivityItem(:hit, :kind) = item;
    final name = context.nameOf(item.actorId);
    final headline = switch (kind) {
      ActivityKind.mention => '$name mentioned you in ${hit.chat.title}',
      ActivityKind.reply => '$name replied to you',
      ActivityKind.reaction => '$name reacted to your message',
    };
    return InkWell(
      onTap: () => context.push<void>(
        ConversationPage(id: hit.chat.id, focusMessageId: hit.message.id),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ActorAvatar(item),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(headline, style: context.text.titleSmall),
                  Text(
                    hit.message.preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 8,
              children: [
                Text(
                  shortWhen(hit.message.sentAt),
                  style: context.text.labelSmall,
                ),
                if (isNew)
                  Badge(smallSize: 9, backgroundColor: context.colors.primary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Avatar of the person who acted, with a marker for what they did.
class _ActorAvatar extends StatelessWidget {
  const _ActorAvatar(this.item);

  final ActivityItem item;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 52,
    height: 50,
    child: Stack(
      children: [
        Avatar(context.nameOf(item.actorId), size: 46),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLowest,
              shape: BoxShape.circle,
              border: Border.all(color: context.colors.outlineVariant),
            ),
            child: item.reaction != null
                ? ReactionIcon(item.reaction!, size: 14)
                : Icon(
                    item.kind == ActivityKind.mention
                        ? Icons.alternate_email_rounded
                        : Icons.reply_rounded,
                    size: 14,
                    color: context.colors.primary,
                  ),
          ),
        ),
      ],
    ),
  );
}
