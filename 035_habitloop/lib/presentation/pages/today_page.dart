import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import '../../domain/insights.dart';
import '../../domain/schedule.dart';
import '../cubits/loop_prefs_cubit.dart';
import '../widgets/habit_tile.dart';
import '../widgets/habit_visuals.dart';
import '../widgets/loop_ring.dart';
import '../widgets/week_strip.dart';
import 'check_in_page.dart';
import 'inbox_page.dart';
import 'library_page.dart';
import 'loop_settings_page.dart';
import 'pauses_page.dart';
import 'routine_page.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  int _daysAgo = 0;

  @override
  Widget build(BuildContext context) {
    final today = context.today;
    final day = addDays(today, -_daysAgo);
    final name = context.select((AccountCubit c) => c.state.user?.name) ?? '';
    final unread = unreadNudges(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_daysAgo == 0 ? 'Today' : Fmt.weekday(day)),
        actions: [
          IconButton(
            tooltip: 'Inbox',
            onPressed: () => context.push<void>(const InboxPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const LoopSettingsPage()),
            icon: Avatar(name, size: 30),
          ),
        ],
      ),
      body: CollectionView<Habit>(
        empty: EmptyState(
          icon: Icons.loop_rounded,
          title: 'Start your first loop',
          message: 'Pick a small habit from the library, or write your own.',
          actionLabel: 'Browse ideas',
          onAction: () => context.push<void>(const LibraryPage()),
        ),
        builder: (context, all) {
          final habits = activeHabits(all);
          final due = [
            for (final h in habits)
              if (h.statusOn(day, today, context.pauses) != DayStatus.notDue) h,
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              WeekStrip(
                habits: habits,
                today: today,
                daysAgo: _daysAgo,
                onSelect: (i) => setState(() => _daysAgo = i),
              ),
              const SizedBox(height: Gap.lg),
              _LoopHeader(habits: due, day: day, today: today),
              if (due.isEmpty)
                const EmptyState(
                  icon: Icons.spa_rounded,
                  title: 'Rest day',
                  message: 'Nothing is due. Enjoy it.',
                )
              else
                for (final part in DayPart.values)
                  _PartSection(
                    part: part,
                    day: day,
                    habits: due.where((h) => h.part == part).toList(),
                  ),
              const SizedBox(height: Gap.xl),
              _CheckInCard(day: day),
            ],
          );
        },
      ),
    );
  }
}

class _LoopHeader extends StatelessWidget {
  const _LoopHeader({
    required this.habits,
    required this.day,
    required this.today,
  });

  final List<Habit> habits;
  final DateTime day;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final pauses = context.pauses;
    final pause = pauses.where((p) => p.covers(day)).firstOrNull;
    final (:done, :due) = tally(habits, day, today, pauses);
    final closed = due > 0 && done == due;
    return Column(
      children: [
        LoopRing(
          segments: [
            for (final habit in habits)
              if (!habit.isSkipped(day, pauses) &&
                  (habit.isDone(day) || !habit.canWait(day)))
                (
                  color: Color(habit.color),
                  progress: habit.kind == HabitKind.limit
                      ? (habit.isDone(day) ? 1 : 0)
                      : habit.progressOn(day),
                ),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                closed ? 'Closed' : '$done/$due',
                style: context.text.displaySmall?.copyWith(
                  color: closed ? context.colors.primary : null,
                ),
              ),
              Text(
                closed ? 'All habits done' : 'habits done',
                style: context.text.bodyMedium?.copyWith(color: context.muted),
              ),
            ],
          ),
        ),
        if (pause != null)
          Padding(
            padding: const EdgeInsets.only(top: Gap.lg),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              onTap: () => context.push<void>(const PausesPage()),
              child: Row(
                children: [
                  const Icon(Icons.beach_access_rounded),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: Text(
                      'Paused until ${Fmt.dayMonth(pause.end)}. Streaks are safe.',
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _PartSection extends StatelessWidget {
  const _PartSection({
    required this.part,
    required this.day,
    required this.habits,
  });

  final DayPart part;
  final DateTime day;
  final List<Habit> habits;

  @override
  Widget build(BuildContext context) {
    final hideDone = context.select((LoopPrefsCubit c) => c.state.hideDone);
    final today = context.today;
    final open = habits
        .where((h) => h.statusOn(day, today, context.pauses) == DayStatus.open)
        .length;
    final visible = [
      for (final h in habits)
        if (!hideDone || !h.isDone(day)) h,
    ];
    if (visible.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 6),
          child: Row(
            children: [
              Icon(part.icon, size: 20, color: context.muted),
              const SizedBox(width: Gap.sm),
              Expanded(
                child: Text(part.label, style: context.text.titleMedium),
              ),
              if (open > 1 && day == today)
                TextButton.icon(
                  onPressed: () => context.push<void>(RoutinePage(part: part)),
                  icon: const Icon(Icons.play_arrow_rounded, size: 20),
                  label: const Text('Start routine'),
                )
              else
                const SizedBox(height: 40),
            ],
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            mainAxisExtent: 148,
            mainAxisSpacing: Gap.md,
            crossAxisSpacing: Gap.md,
          ),
          itemCount: visible.length,
          itemBuilder: (_, i) => HabitTile(habit: visible[i], day: day),
        ),
      ],
    );
  }
}

class _CheckInCard extends StatelessWidget {
  const _CheckInCard({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final checkIn = context.watch<CollectionCubit<CheckIn>>().byId(
      CheckIn.idFor(day),
    );
    return AppCard(
      onTap: () => context.push<void>(CheckInPage(day: day)),
      child: Row(
        children: [
          Icon(
            checkIn == null
                ? Icons.add_reaction_outlined
                : moodFaces[checkIn.mood - 1],
            size: 32,
            color: checkIn == null
                ? context.muted
                : context.readable(moodColors[checkIn.mood - 1]),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  checkIn == null
                      ? 'How was the day?'
                      : '${moodNames[checkIn.mood - 1]} day',
                  style: context.text.titleMedium,
                ),
                Text(
                  checkIn == null
                      ? 'A mood and one line are enough'
                      : checkIn.note.isEmpty
                      ? 'Tap to add a note'
                      : checkIn.note,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.muted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
