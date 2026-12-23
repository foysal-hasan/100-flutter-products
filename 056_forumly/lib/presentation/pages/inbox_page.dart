import 'package:forumly/core/core.dart';

import '../../domain/forum.dart';
import '../../domain/inbox.dart';
import '../cubits/settings_cubit.dart';
import '../forum_scope.dart';
import 'moderation_page.dart';
import 'thread_page.dart';

enum _Filter { all, unread, moderation }

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  _Filter _filter = _Filter.all;

  void _open(InboxItem item) {
    context.read<SettingsCubit>().markRead([item.id]);
    if (item.threadId case final id?) {
      context.push<void>(ThreadPage(threadId: id));
    } else if (item.kind == InboxKind.needsReview) {
      context.push<void>(const ModerationPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watchInbox();
    final read = context.select((SettingsCubit c) => c.state.readInbox);
    final now = DateTime.now();
    final hasUnread = items.any((i) => i.isUnread(read, now));
    final visible = [
      for (final i in items)
        if (switch (_filter) {
          _Filter.all => true,
          _Filter.unread => i.isUnread(read, now),
          _Filter.moderation => i.kind.isModeration,
        })
          i,
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<SettingsCubit>().markRead(
                    items.map((i) => i.id),
                  )
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Reply>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 24),
          children: [
            ChoiceChips<_Filter>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              values: _Filter.values,
              selected: _filter,
              labelOf: (f) => switch (f) {
                _Filter.all => 'Everything',
                _Filter.unread => 'Unread',
                _Filter.moderation => 'Moderation',
              },
              onSelected: (f) => setState(() => _filter = f),
            ),
            const SizedBox(height: Gap.sm),
            if (visible.isEmpty)
              const EmptyState(
                icon: Icons.mark_email_read_rounded,
                title: 'All caught up',
                message: 'Replies, mentions and answers land here.',
              ),
            for (final item in visible)
              _InboxRow(
                key: ValueKey(item.id),
                item: item,
                isUnread: item.isUnread(read, now),
                onTap: () => _open(item),
              ),
          ],
        ),
      ),
    );
  }
}

class _InboxRow extends StatelessWidget {
  const _InboxRow({
    super.key,
    required this.item,
    required this.isUnread,
    required this.onTap,
  });

  final InboxItem item;
  final bool isUnread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final forum = context.readForum();
    final actor = item.actorId == null
        ? null
        : context.nameOf(forum, item.actorId!);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Material(
      color: isUnread
          ? context.colors.primary.withValues(alpha: 0.06)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: isUnread
            ? null
            : () => context.read<SettingsCubit>().markUnread(item.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InboxIcon(kind: item.kind, actor: actor),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          if (actor != null)
                            TextSpan(
                              text: '$actor ',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          TextSpan(
                            text: item.kind == InboxKind.needsReview
                                ? 'A post needs a moderator'
                                : item.kind.label,
                          ),
                        ],
                      ),
                      style: context.text.bodyMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.preview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: muted?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(Fmt.ago(item.at), style: muted),
                  ],
                ),
              ),
              if (isUnread)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 6),
                  child: CircleAvatar(
                    radius: 4.5,
                    backgroundColor: context.colors.tertiary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InboxIcon extends StatelessWidget {
  const _InboxIcon({required this.kind, required this.actor});

  final InboxKind kind;
  final String? actor;

  @override
  Widget build(BuildContext context) {
    final tone = switch (kind) {
      InboxKind.accepted => const Color(0xFF16A34A),
      InboxKind.needsReview => context.colors.error,
      InboxKind.mention => context.colors.tertiary,
      _ => context.colors.primary,
    };
    if (actor == null) {
      return CircleAvatar(
        radius: 21,
        backgroundColor: tone.withValues(alpha: 0.13),
        child: Icon(kind.icon, size: 20, color: tone),
      );
    }
    return SizedBox.square(
      dimension: 44,
      child: Stack(
        children: [
          Avatar(actor!, size: 40),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: tone,
                shape: BoxShape.circle,
                border: Border.all(
                  width: 2,
                  color: Theme.of(context).scaffoldBackgroundColor,
                ),
              ),
              child: Icon(kind.icon, size: 11, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
