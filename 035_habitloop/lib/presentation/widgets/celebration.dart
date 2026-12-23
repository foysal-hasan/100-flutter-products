import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import '../../domain/insights.dart';
import '../cubits/loop_prefs_cubit.dart';
import '../pages/check_in_page.dart';
import 'loop_ring.dart';

/// Opens a sheet when the last habit of today is completed.
class CelebrationHost extends StatelessWidget {
  const CelebrationHost({super.key, required this.child});

  final Widget child;

  static bool _closed(BuildContext context, List<Habit> all) {
    final today = context.read<LoopPrefsCubit>().state.todayAt(DateTime.now());
    final pauses = context.read<CollectionCubit<Pause>>().items;
    final (:done, :due) = tally(activeHabits(all), today, today, pauses);
    return due > 0 && done == due;
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<CollectionCubit<Habit>, CollectionState<Habit>>(
        // Only edits count: loading and adding or removing habits do not.
        listenWhen: (before, after) =>
            before.status == LoadStatus.ready &&
            after.status == LoadStatus.ready &&
            before.items.length == after.items.length &&
            !_closed(context, before.items) &&
            _closed(context, after.items),
        listener: (context, state) {
          if (!context.read<LoopPrefsCubit>().state.celebrate) return;
          context.sheet<void>((_) => _ClosedSheet(habits: state.items));
        },
        child: child,
      );
}

class _ClosedSheet extends StatelessWidget {
  const _ClosedSheet({required this.habits});

  final List<Habit> habits;

  @override
  Widget build(BuildContext context) {
    final today = context.read<LoopPrefsCubit>().state.todayAt(DateTime.now());
    final pauses = context.read<CollectionCubit<Pause>>().items;
    final done = [
      for (final h in activeHabits(habits))
        if (h.statusOn(today, today, pauses) == DayStatus.done) h,
    ];
    final checkedIn =
        context.read<CollectionCubit<CheckIn>>().byId(CheckIn.idFor(today)) !=
        null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Gap.sm),
        Center(
          child: LoopRing(
            size: 160,
            segments: [
              for (final h in done) (color: Color(h.color), progress: 1),
            ],
            child: Icon(
              Icons.check_rounded,
              size: 68,
              color: context.colors.primary,
            ),
          ),
        ),
        const SizedBox(height: Gap.xl),
        Text(
          'Loop closed',
          textAlign: TextAlign.center,
          style: context.text.headlineMedium,
        ),
        Text(
          'All ${done.length} habits are done for today.',
          textAlign: TextAlign.center,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.xl),
        FilledButton(
          onPressed: () {
            context.pop<void>();
            if (!checkedIn) context.push<void>(CheckInPage(day: today));
          },
          child: Text(checkedIn ? 'Nice' : 'How was the day?'),
        ),
      ],
    );
  }
}
