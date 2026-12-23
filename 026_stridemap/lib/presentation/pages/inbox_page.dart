import 'package:stridemap/core/core.dart';

import '../../domain/activity.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/run_context.dart';
import 'race_page.dart';
import 'run_detail_page.dart';
import 'shoe_page.dart';
import 'workout_sheet.dart';

List<ActivityItem> _activity(BuildContext context) {
  final prefs = context.prefs;
  return buildActivity(
    runs: context.runs,
    shoes: context.shoes,
    workouts: context.workouts,
    races: context.races,
    weeklyGoalKm: prefs.weeklyGoalKm,
    firstDay: prefs.firstDay,
    unit: prefs.unit,
    now: DateTime.now(),
  );
}

/// Items newer than the last visit; the last week on first use.
int unreadActivity(BuildContext context) {
  final seen =
      context.prefs.inboxSeenAt ??
      DateTime.now().subtract(const Duration(days: 7));
  return _activity(context).where((i) => i.at.isAfter(seen)).length;
}

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  late final DateTime _seenAt;

  @override
  void initState() {
    super.initState();
    final prefs = context.read<PrefsCubit>();
    _seenAt =
        prefs.state.inboxSeenAt ??
        DateTime.now().subtract(const Duration(days: 7));
    WidgetsBinding.instance.addPostFrameCallback((_) => prefs.markInboxSeen());
  }

  void _open(ActivityItem item) {
    switch (item.kind) {
      case ActivityKind.record || ActivityKind.weeklyGoal:
        context.push<void>(RunDetailPage(runId: item.targetId));
      case ActivityKind.shoe:
        context.push<void>(ShoePage(shoeId: item.targetId));
      case ActivityKind.missed:
        context.sheet<void>((_) => WorkoutSheet(workoutId: item.targetId));
      case ActivityKind.race:
        context.push<void>(RacePage(raceId: item.targetId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _activity(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All quiet',
              message: 'Records, goals and gear reminders show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(indent: 76),
              itemBuilder: (context, i) {
                final item = items[i];
                final (icon, color) = _style(context, item.kind);
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.16),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  title: Text(item.title, style: context.text.titleMedium),
                  subtitle: Text('${item.body}\n${Fmt.ago(item.at)}'),
                  isThreeLine: true,
                  trailing: item.at.isAfter(_seenAt)
                      ? Badge(backgroundColor: context.colors.primary)
                      : null,
                  onTap: () => _open(item),
                );
              },
            ),
    );
  }

  (IconData, Color) _style(BuildContext context, ActivityKind kind) =>
      switch (kind) {
        ActivityKind.record => (
          Icons.emoji_events_rounded,
          const Color(0xFFD99A06),
        ),
        ActivityKind.weeklyGoal => (
          Icons.check_circle_rounded,
          context.colors.tertiary,
        ),
        ActivityKind.shoe => (
          Icons.do_not_step_rounded,
          context.colors.primary,
        ),
        ActivityKind.missed => (Icons.event_busy_rounded, context.colors.error),
        ActivityKind.race => (Icons.flag_rounded, const Color(0xFF6366F1)),
      };
}
