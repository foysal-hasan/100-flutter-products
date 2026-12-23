import 'package:habitloop/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/habit.dart';
import '../../domain/insights.dart';
import '../../domain/nudges.dart';
import '../cubits/loop_prefs_cubit.dart';
import '../widgets/habit_visuals.dart';
import 'challenge_page.dart';
import 'check_in_page.dart';
import 'habit_page.dart';

List<Nudge> watchNudges(BuildContext context) => buildNudges(
  habits: activeHabits(context.watch<CollectionCubit<Habit>>().state.items),
  challenges: context.watch<CollectionCubit<Challenge>>().state.items,
  checkIns: context.watch<CollectionCubit<CheckIn>>().state.items,
  pauses: context.pauses,
  now: DateTime.now(),
  today: context.today,
);

int unreadNudges(BuildContext context) {
  final read = context.watch<LoopPrefsCubit>().state.readNudges;
  return watchNudges(context).where((n) => !read.contains(n.id)).length;
}

extension on NudgeKind {
  IconData get icon => switch (this) {
    NudgeKind.atRisk => Icons.local_fire_department_rounded,
    NudgeKind.quota => Icons.date_range_rounded,
    NudgeKind.challenge => Icons.flag_rounded,
    NudgeKind.milestone => Icons.star_rounded,
    NudgeKind.won => Icons.emoji_events_rounded,
    NudgeKind.checkIn => Icons.add_reaction_rounded,
  };

  Color get color => switch (this) {
    NudgeKind.atRisk => const Color(0xFFEA580C),
    NudgeKind.quota => const Color(0xFF2563EB),
    NudgeKind.challenge => const Color(0xFFDC2626),
    NudgeKind.milestone => const Color(0xFFCA8A04),
    NudgeKind.won => const Color(0xFF16A34A),
    NudgeKind.checkIn => const Color(0xFF7C3AED),
  };
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, Nudge nudge, List<Nudge> all) {
    context.read<LoopPrefsCubit>().markRead([nudge.id], all.map((n) => n.id));
    final today = context.read<LoopPrefsCubit>().state.todayAt(DateTime.now());
    context.push<void>(switch (nudge) {
      Nudge(:final habitId?) => HabitPage(habitId: habitId),
      Nudge(:final challengeId?) => ChallengePage(challengeId: challengeId),
      _ => CheckInPage(day: today),
    });
  }

  @override
  Widget build(BuildContext context) {
    final nudges = watchNudges(context);
    final read = context.watch<LoopPrefsCubit>().state.readNudges;
    final hasUnread = nudges.any((n) => !read.contains(n.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () {
                    final ids = nudges.map((n) => n.id);
                    context.read<LoopPrefsCubit>().markRead(ids, ids);
                  }
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: nudges.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing urgent',
              message: 'Streaks at risk and tight challenges show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: nudges.length,
              separatorBuilder: (_, _) => const SizedBox(height: Gap.sm),
              itemBuilder: (context, i) => _NudgeTile(
                nudge: nudges[i],
                unread: !read.contains(nudges[i].id),
                onTap: () => _open(context, nudges[i], nudges),
              ),
            ),
    );
  }
}

class _NudgeTile extends StatelessWidget {
  const _NudgeTile({
    required this.nudge,
    required this.unread,
    required this.onTap,
  });

  final Nudge nudge;
  final bool unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Row(
      children: [
        CircleAvatar(
          radius: 21,
          backgroundColor: nudge.kind.color.withValues(alpha: 0.14),
          child: Icon(
            nudge.kind.icon,
            size: 22,
            color: context.readable(nudge.kind.color),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nudge.title,
                style: context.text.titleMedium?.copyWith(
                  fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              Text(
                nudge.body,
                style: context.text.bodyMedium?.copyWith(color: context.muted),
              ),
            ],
          ),
        ),
        if (unread)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(left: Gap.sm),
            decoration: BoxDecoration(
              color: context.colors.primary,
              shape: BoxShape.circle,
            ),
          ),
      ],
    ),
  );
}
