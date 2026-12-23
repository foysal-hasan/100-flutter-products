import 'package:pulsefit/core/core.dart';

import '../cubits/session_cubit.dart';
import '../training_context.dart';

/// Sets of the current exercise with an undoable delete.
class LoggedSets extends StatelessWidget {
  const LoggedSets({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SessionCubit>();
    final sets = [
      for (final (i, set) in cubit.state.sets.indexed)
        if (set.exercise == cubit.exercise.name) (i, set),
    ];
    if (sets.isEmpty) return const SizedBox.shrink();
    var number = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Logged'),
        for (final (index, set) in sets)
          Row(
            children: [
              SizedBox(
                width: 76,
                child: Text(
                  set.warmUp ? 'Warm-up' : 'Set ${++number}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '${context.unit.load(set.weight)} × ${set.reps}',
                  style: context.text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Delete set',
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  final removed = cubit.removeSet(index);
                  context.undoToast('Set deleted', () {
                    if (!cubit.isClosed) cubit.restoreSet(index, removed);
                  });
                },
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
      ],
    );
  }
}
