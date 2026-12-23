import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/race.dart';
import '../../domain/run.dart';
import '../../domain/workout.dart';
import '../cubits/live_run_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/live_run_page.dart';

/// Live domain data for build methods.
extension RunContext on BuildContext {
  RunPrefs get prefs => watch<PrefsCubit>().state;
  List<Run> get runs => watch<CollectionCubit<Run>>().items;
  List<Shoe> get shoes => watch<CollectionCubit<Shoe>>().items;
  List<SavedRoute> get savedRoutes =>
      watch<CollectionCubit<SavedRoute>>().items;
  List<Workout> get workouts => watch<CollectionCubit<Workout>>().items;
  List<Race> get races => watch<CollectionCubit<Race>>().items;

  /// Starts recording, after the countdown when it is enabled.
  Future<void> startRun(RunSetup setup) => push<void>(
    LiveRunPage(
      setup: setup,
      countdown: read<PrefsCubit>().state.countdown ? 3 : 0,
    ),
  );

  /// Deletes [item] and offers to put it back.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = read<CollectionCubit<T>>();
    final messenger = ScaffoldMessenger.of(this);
    cubit.remove(item.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.add(item),
          ),
        ),
      );
  }
}

/// The shoe used most recently that is not retired.
Shoe? defaultShoe(List<Shoe> shoes, List<Run> runs) {
  final active = shoes.where((s) => !s.retired).toList();
  final ordered = [...runs]..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  for (final run in ordered) {
    for (final shoe in active) {
      if (shoe.id == run.shoeId) return shoe;
    }
  }
  return active.firstOrNull;
}

Color runTypeColor(RunType type) => switch (type) {
  RunType.easy => const Color(0xFF14B8A6),
  RunType.long => const Color(0xFF6366F1),
  RunType.tempo => const Color(0xFFF97316),
  RunType.intervals => const Color(0xFFEF4444),
  RunType.recovery => const Color(0xFF38A3E8),
  RunType.race => const Color(0xFFD99A06),
};

IconData runTypeIcon(RunType type) => switch (type) {
  RunType.easy => Icons.directions_run_rounded,
  RunType.long => Icons.landscape_rounded,
  RunType.tempo => Icons.speed_rounded,
  RunType.intervals => Icons.bolt_rounded,
  RunType.recovery => Icons.spa_rounded,
  RunType.race => Icons.flag_rounded,
};

/// Rounded square with the icon of a run type.
class RunTypeBadge extends StatelessWidget {
  const RunTypeBadge(
    this.type, {
    super.key,
    this.size = 44,
    this.muted = false,
  });

  final RunType type;
  final double size;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final color = muted ? context.colors.outline : runTypeColor(type);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(runTypeIcon(type), color: color, size: size * 0.5),
    );
  }
}
