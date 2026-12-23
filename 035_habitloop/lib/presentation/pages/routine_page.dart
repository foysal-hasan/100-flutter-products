import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import '../widgets/habit_visuals.dart';
import '../widgets/log_sheet.dart';

/// Walks through the open habits of a part of the day, one at a time.
class RoutinePage extends StatefulWidget {
  const RoutinePage({super.key, required this.part});

  final DayPart part;

  @override
  State<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends State<RoutinePage> {
  List<String>? _queue;
  int _index = 0;
  int _finished = 0;

  void _next({required bool done}) => setState(() {
    _index++;
    if (done) _finished++;
  });

  @override
  Widget build(BuildContext context) {
    final today = context.today;
    final pauses = context.pauses;
    final cubit = context.watch<CollectionCubit<Habit>>();
    // The list is fixed on opening, so finished habits do not shift it.
    final queue = _queue ??= [
      for (final h in activeHabits(cubit.items))
        if (h.part == widget.part &&
            h.statusOn(today, today, pauses) == DayStatus.open)
          h.id,
    ];
    final habit = _index < queue.length ? cubit.byId(queue[_index]) : null;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.part.label} routine')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                spacing: 6,
                children: [
                  for (var i = 0; i < queue.length; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 6,
                        decoration: BoxDecoration(
                          color: i < _index
                              ? context.colors.primary
                              : i == _index
                              ? context.colors.primary.withValues(alpha: 0.4)
                              : context.colors.outlineVariant,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: habit == null
                  ? EmptyState(
                      icon: Icons.celebration_rounded,
                      title: 'Routine finished',
                      message:
                          '$_finished of ${queue.length} done. The rest can wait for later today.',
                      actionLabel: 'Back to today',
                      onAction: () => context.pop<void>(),
                    )
                  : _Step(
                      habit: habit,
                      day: today,
                      onDone: () => _next(done: true),
                      onLater: () => _next(done: false),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.habit,
    required this.day,
    required this.onDone,
    required this.onLater,
  });

  final Habit habit;
  final DateTime day;
  final VoidCallback onDone;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final color = Color(habit.color);
    final isAmount = habit.kind == HabitKind.amount;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  HabitBadge(habit: habit, size: 112),
                  const SizedBox(height: Gap.xl),
                  if (habit.cue.isNotEmpty)
                    Text(
                      habit.cue,
                      textAlign: TextAlign.center,
                      style: context.text.bodyLarge?.copyWith(
                        color: context.muted,
                      ),
                    ),
                  Text(
                    habit.name,
                    textAlign: TextAlign.center,
                    style: context.text.headlineLarge,
                  ),
                  if (isAmount) ...[
                    const SizedBox(height: Gap.xl),
                    AmountStepper(
                      value: habit.amountOn(day),
                      target: habit.target,
                      unit: habit.unit,
                      color: color,
                      onChanged: (v) =>
                          context.saveDay(habit, habit.logged(day, v), day),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onLater,
                  child: const Text('Later'),
                ),
              ),
              const SizedBox(width: Gap.md),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (!habit.isDone(day)) {
                      context.saveDay(
                        habit,
                        habit.logged(day, habit.target),
                        day,
                      );
                    }
                    onDone();
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: Text(
                    isAmount && !habit.isDone(day)
                        ? 'All ${habit.target} done'
                        : 'Done',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
