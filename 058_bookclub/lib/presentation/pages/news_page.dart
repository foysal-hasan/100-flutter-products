import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../../domain/reading_room.dart';
import '../cubits/settings_cubit.dart';
import '../room_scope.dart';
import 'book_page.dart';
import 'club_page.dart';
import 'meeting_page.dart';

/// Replies, reminders and club events, computed from the collections.
class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  void _open(BuildContext context, NewsItem item) {
    context.read<SettingsCubit>().markRead([item.id]);
    final page = item.meetingId != null
        ? MeetingPage(meetingId: item.meetingId!)
        : item.bookId != null
        ? BookPage(bookId: item.bookId!)
        : ClubPage(
            clubId: item.clubId!,
            tab: switch (item.kind) {
              NewsKind.leading => ClubTab.vote,
              NewsKind.behind => ClubTab.read,
              _ => ClubTab.talk,
            },
          );
    context.push<void>(page);
  }

  @override
  Widget build(BuildContext context) {
    final news = context.watchNews();
    final room = context.readRoom();
    final read = context.select((SettingsCubit c) => c.state.readNews);
    final now = DateTime.now();
    bool isUnread(NewsItem n) =>
        !read.contains(n.id) && now.difference(n.at).inDays < 7;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          IconButton(
            tooltip: 'Mark all read',
            onPressed: news.any(isUnread)
                ? () => context.read<SettingsCubit>().markRead(
                    news.map((n) => n.id),
                  )
                : null,
            icon: const Icon(Icons.done_all_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Book>(
        builder: (context, _) => news.isEmpty
            ? const EmptyState(
                icon: Icons.notifications_none_rounded,
                title: 'All quiet',
                message: 'Replies and reminders from your clubs land here.',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                itemCount: news.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (_, i) => _NewsRow(
                  item: news[i],
                  actor: news[i].actorId == null
                      ? null
                      : context.nameOf(room, news[i].actorId!),
                  isUnread: isUnread(news[i]),
                  onTap: () => _open(context, news[i]),
                ),
              ),
      ),
    );
  }
}

class _NewsRow extends StatelessWidget {
  const _NewsRow({
    required this.item,
    required this.actor,
    required this.isUnread,
    required this.onTap,
  });

  final NewsItem item;
  final String? actor;
  final bool isUnread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = switch (item.kind) {
      NewsKind.behind || NewsKind.cancelled => context.colors.error,
      NewsKind.finished => const Color(0xFF3F7D3A),
      _ => context.colors.primary,
    };
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (actor != null)
              Avatar(actor!, size: 40)
            else
              CircleAvatar(
                radius: 20,
                backgroundColor: tone.withValues(alpha: 0.13),
                child: Icon(item.kind.icon, size: 20, color: tone),
              ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    actor == null
                        ? item.kind.label
                        : '$actor ${item.kind.label}',
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Fmt.ago(item.at),
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isUnread)
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 6),
                child: CircleAvatar(
                  radius: 4.5,
                  backgroundColor: context.colors.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
