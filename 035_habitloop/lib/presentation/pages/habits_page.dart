import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import '../../domain/streaks.dart';
import '../../domain/strength.dart';
import '../widgets/habit_visuals.dart';

import 'habit_page.dart';
import 'library_page.dart';
import 'pauses_page.dart';

/// All habits in the user's order, with archived ones below.
class HabitsPage extends StatefulWidget {
  const HabitsPage({super.key});

  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  String _query = '';
  bool _reordering = false;

  Future<void> _reorder(List<Habit> habits, int from, int to) async {
    final cubit = context.read<CollectionCubit<Habit>>();
    final next = [...habits];
    final moved = next.removeAt(from);
    next.insert(to, moved);
    for (final (i, habit) in next.indexed) {
      if (habit.position != i) await cubit.update(habit.copyWith(position: i));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Habits'),
      actions: [
        IconButton(
          tooltip: 'Breaks',
          onPressed: () => context.push<void>(const PausesPage()),
          icon: const Icon(Icons.beach_access_outlined),
        ),
        IconButton(
          tooltip: _reordering ? 'Finish sorting' : 'Sort habits',
          onPressed: () => setState(() => _reordering = !_reordering),
          icon: Icon(
            _reordering ? Icons.check_rounded : Icons.swap_vert_rounded,
          ),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'add_habit',
      onPressed: () => context.push<void>(const LibraryPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New habit'),
    ),
    body: CollectionView<Habit>(
      empty: const EmptyState(
        icon: Icons.loop_rounded,
        title: 'No habits yet',
        message: 'Small and daily beats big and rare.',
      ),
      builder: (context, all) {
        final active = activeHabits(all);
        if (_reordering) {
          return ReorderableListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            buildDefaultDragHandles: false,
            onReorderItem: (from, to) => _reorder(active, from, to),
            children: [
              for (final (i, habit) in active.indexed)
                ListTile(
                  key: ValueKey(habit.id),
                  contentPadding: EdgeInsets.zero,
                  leading: HabitBadge(habit: habit),
                  title: Text(habit.name),
                  trailing: ReorderableDragStartListener(
                    index: i,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.drag_handle_rounded),
                    ),
                  ),
                ),
            ],
          );
        }
        final text = _query.trim().toLowerCase();
        bool matches(Habit h) => h.name.toLowerCase().contains(text);
        final shown = active.where(matches).toList();
        final archived = all.where((h) => h.archived && matches(h)).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            SearchField(
              hint: 'Search habits',
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: Gap.md),
            if (shown.isEmpty && archived.isEmpty)
              const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matching habits',
              ),
            for (final habit in shown) _HabitRow(habit: habit),
            if (archived.isNotEmpty) const SectionHeader('Archived'),
            for (final habit in archived)
              Opacity(opacity: 0.65, child: _HabitRow(habit: habit)),
          ],
        );
      },
    ),
  );
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final today = context.today;
    final pauses = context.pauses;
    final strength = strengthSeries(habit, today, pauses, days: 1);
    final streak = currentStreak(habit, today, pauses);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(HabitPage(habitId: habit.id)),
        child: Row(
          children: [
            HabitBadge(habit: habit, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    [
                      habit.schedule.label,
                      if (habit.kind == HabitKind.amount)
                        habit.describe(habit.target),
                      if (habit.kind == HabitKind.limit)
                        'max ${habit.describe(habit.target)}',
                    ].join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.muted,
                    ),
                  ),
                  const SizedBox(height: Gap.sm),
                  LinearProgressIndicator(
                    value: strength.lastOrNull ?? 0,
                    minHeight: 6,
                    color: Color(habit.color),
                    backgroundColor: context.colors.outlineVariant,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.lg),
            Column(
              children: [
                Text('${streak.length}', style: context.text.titleLarge),
                Text(
                  streak.unit,
                  style: context.text.labelSmall?.copyWith(
                    color: context.muted,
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
