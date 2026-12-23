import 'package:lingoleap/core/core.dart';

import '../../domain/notice.dart';
import '../../domain/planner.dart';
import '../cubits/learner_cubit.dart';
import '../start_session.dart';
import '../study_context.dart';
import '../widgets/palette.dart';
import 'medals_page.dart';
import 'shop_page.dart';
import 'streak_page.dart';

/// Reminders and rewards computed from the learner's data. Pops with a
/// shell tab index when one should be shown.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  /// Shell tab returned when the league notice is opened.
  static const leagueTab = 3;

  (IconData, Color) _style(BuildContext context, NoticeKind kind) =>
      switch (kind) {
        NoticeKind.streak => (
          Icons.local_fire_department_rounded,
          context.colors.tertiary,
        ),
        NoticeKind.words => (Icons.translate_rounded, context.colors.primary),
        NoticeKind.quest => (Icons.flag_rounded, const Color(0xFF9A6BFF)),
        NoticeKind.medal => (
          Icons.workspace_premium_rounded,
          context.colors.tertiary,
        ),
        NoticeKind.freeze => (Icons.ac_unit_rounded, gemColor),
        NoticeKind.league => (Icons.shield_rounded, context.colors.primary),
        NoticeKind.hearts => (Icons.favorite_rounded, context.colors.error),
      };

  void _open(BuildContext context, Notice notice) {
    final learner = context.read<LearnerCubit>()..markRead([notice.id]);
    switch (notice.kind) {
      case NoticeKind.words:
        context.startPractice(PracticeFocus.due);
      case NoticeKind.quest:
        final quest = context.readQuest(notice.id);
        if (quest != null) {
          learner.claim(quest.rewardId, quest.goal.gems);
          context.toast('${quest.goal.gems} gems collected');
        }
      case NoticeKind.medal:
        context.push<void>(const MedalsPage());
      case NoticeKind.streak || NoticeKind.freeze:
        context.push<void>(const StreakPage());
      case NoticeKind.hearts:
        context.push<void>(const ShopPage());
      case NoticeKind.league:
        context.pop(leagueTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notices = context.watchNotices;
    final read = context.watchLearner?.readNotices ?? const <String>{};
    final unread = notices.where((n) => !read.contains(n.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: unread.isEmpty
                ? null
                : () => context.read<LearnerCubit>().markRead([
                    for (final n in notices) n.id,
                  ]),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All quiet',
              message: 'Reviews, rewards and streak news show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final notice = notices[i];
                final (icon, color) = _style(context, notice.kind);
                final isUnread = !read.contains(notice.id);
                return AppCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => _open(context, notice),
                  child: Row(
                    spacing: 12,
                    children: [
                      CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.15),
                        child: Icon(icon, color: color, size: 22),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notice.title,
                              style: context.text.titleSmall?.copyWith(
                                fontSize: 15,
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
