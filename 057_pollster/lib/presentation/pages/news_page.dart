import 'package:pollster/core/core.dart';

import '../../domain/poll.dart';
import '../../domain/poll_view.dart';
import '../cubits/settings_cubit.dart';
import '../poll_scope.dart';
import 'poll_page.dart';

/// Results, reminders and reactions, computed from the polls themselves.
class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  static String _groupOf(DateTime at, DateTime now) {
    final days = now.dateOnly.difference(at.dateOnly).inDays;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    return days < 7 ? 'This week' : 'Earlier';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final view = context.watchPolls();
    final news = buildNews(view, now);
    final read = context.select((SettingsCubit c) => c.state.readNews);
    final groups = <String, List<NewsItem>>{};
    for (final n in news) {
      (groups[_groupOf(n.at, now)] ??= []).add(n);
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          IconButton(
            tooltip: 'Mark all read',
            onPressed: !news.any((n) => n.isUnread(read, now))
                ? null
                : () => context.read<SettingsCubit>().markRead(
                    news.map((n) => n.id),
                  ),
            icon: const Icon(Icons.done_all_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Poll>(
        builder: (context, _) => news.isEmpty
            ? const EmptyState(
                icon: Icons.notifications_none_rounded,
                title: 'Quiet so far',
                message: 'Results and comments on your polls land here.',
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  for (final MapEntry(:key, :value) in groups.entries) ...[
                    SectionHeader(
                      key,
                      padding: const EdgeInsets.only(top: 16, bottom: 10),
                    ),
                    Card(
                      child: Column(
                        children: [
                          for (final (i, item) in value.indexed) ...[
                            if (i > 0) const Divider(indent: 68),
                            _NewsRow(
                              item: item,
                              actor: item.actorId == null
                                  ? null
                                  : context.nameOf(view, item.actorId!),
                              isUnread: item.isUnread(read, now),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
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
  });

  final NewsItem item;
  final String? actor;
  final bool isUnread;

  @override
  Widget build(BuildContext context) {
    final tone = switch (item.kind) {
      NewsKind.guessRight => const Color(0xFFB7791F),
      NewsKind.endingSoon => const Color(0xFFEA580C),
      NewsKind.milestone => const Color(0xFF15803D),
      _ => context.colors.primary,
    };
    return InkWell(
      onTap: () {
        context.read<SettingsCubit>().markRead([item.id]);
        context.push<void>(PollPage(pollId: item.pollId));
      },
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (actor != null)
              Avatar(actor!, size: 40)
            else
              CircleAvatar(
                radius: 20,
                backgroundColor: tone.withValues(alpha: 0.14),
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
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Fmt.ago(item.at).replaceAll(' ago', ''),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (isUnread)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: CircleAvatar(
                      radius: 4.5,
                      backgroundColor: context.colors.primary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
