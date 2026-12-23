import 'package:quizarena/core/core.dart';

import '../../domain/notice.dart';
import '../arena_context.dart';
import '../cubits/player_cubit.dart';
import '../widgets/category_style.dart';
import 'daily_page.dart';
import 'duel_page.dart';
import 'medals_page.dart';

/// Turns, results and rewards computed from the player's data.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  (IconData, Color) _style(NoticeKind kind) => switch (kind) {
    NoticeKind.turn => (Icons.sports_mma_rounded, const Color(0xFFEAB308)),
    NoticeKind.expiring => (
      Icons.hourglass_bottom_rounded,
      const Color(0xFFF97316),
    ),
    NoticeKind.result => (Icons.scoreboard_rounded, const Color(0xFF3B82F6)),
    NoticeKind.daily => (Icons.today_rounded, const Color(0xFFA855F7)),
    NoticeKind.medal => (Icons.workspace_premium_rounded, goodColor),
  };

  void _open(BuildContext context, Notice notice) {
    _markRead(context, [notice]);
    context.push<void>(switch (notice.kind) {
      NoticeKind.daily => const DailyPage(),
      NoticeKind.medal => const MedalsPage(),
      _ => DuelPage(duelId: notice.targetId),
    });
  }

  void _markRead(BuildContext context, List<Notice> notices) =>
      context.read<PlayerCubit>().change(
        (p) => p.copyWith(
          readNotices: {...p.readNotices, for (final n in notices) n.id},
        ),
      );

  @override
  Widget build(BuildContext context) {
    final notices = context.watchNotices;
    final read = context.watchPlayer.readNotices;
    final hasUnread = notices.any((n) => !read.contains(n.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: hasUnread ? () => _markRead(context, notices) : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing new',
              message: 'Challenges and duel results land here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final notice = notices[i];
                final (icon, color) = _style(notice.kind);
                final isUnread = !read.contains(notice.id);
                return AppCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => _open(context, notice),
                  child: Row(
                    spacing: 12,
                    children: [
                      CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.2),
                        child: Icon(
                          icon,
                          color: readable(context, color),
                          size: 22,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(
                              notice.title,
                              style: context.text.titleSmall?.copyWith(
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            Text(
                              notice.body,
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isUnread)
                        CircleAvatar(
                          radius: 5,
                          backgroundColor: context.colors.primary,
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
