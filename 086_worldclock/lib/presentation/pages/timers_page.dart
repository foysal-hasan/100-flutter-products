import 'package:worldclock/core/core.dart';

import '../../domain/timing.dart';
import '../cubits/countdowns_cubit.dart';
import '../widgets/common.dart';
import '../widgets/ticking.dart';
import '../widgets/timer_sheet.dart';

class TimersPage extends StatelessWidget {
  const TimersPage({super.key});

  Future<void> _create(BuildContext context) async {
    final countdowns = context.read<CountdownsCubit>();
    final presets = context.read<CollectionCubit<TimerPreset>>();
    final draft = await context.sheet<TimerDraft>((_) => const TimerSheet());
    if (draft == null) return;
    countdowns.begin(draft.label, Duration(seconds: draft.seconds));
    if (draft.isSaved) {
      presets.add(
        TimerPreset(id: newId(), label: draft.label, seconds: draft.seconds),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Timers'),
      actions: [
        IconButton(
          tooltip: 'New timer',
          onPressed: () => _create(context),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: Ticking(
      builder: (context, utc) {
        final timers = context.watch<CountdownsCubit>().state;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            if (timers.isEmpty)
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: EmptyState(
                  icon: Icons.hourglass_empty_rounded,
                  title: 'Nothing counting down',
                  message: 'Start a preset below or set your own.',
                  actionLabel: 'New timer',
                  onAction: () => _create(context),
                ),
              ),
            for (final timer in timers)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TimerCard(timer: timer, now: utc),
              ),
            const SectionHeader('Presets'),
            const _PresetGrid(),
          ],
        );
      },
    ),
  );
}

class _TimerCard extends StatelessWidget {
  const _TimerCard({required this.timer, required this.now});

  final Countdown timer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CountdownsCubit>();
    final left = timer.leftAt(now);
    final isDone = left == Duration.zero;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
      child: Row(
        children: [
          ProgressRing(
            value: left.inMilliseconds / timer.total.inMilliseconds,
            size: 62,
            thickness: 6,
            color: context.colors.tertiary,
            child: IconButton(
              tooltip: timer.isRunning ? 'Pause' : 'Start',
              onPressed: () => cubit.toggle(timer),
              icon: Icon(
                isDone
                    ? Icons.replay_rounded
                    : timer.isRunning
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    isDone ? 'Done' : Fmt.clock(left),
                    style: context.text.headlineSmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                Text(
                  timer.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => cubit.addMinute(timer),
            child: const Text('+1 min'),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'Timer options',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => cubit.restart(timer),
                child: const Text('Reset'),
              ),
              PopupMenuItem(
                value: () => cubit.remove(timer.id),
                child: const Text('Remove'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PresetGrid extends StatelessWidget {
  const _PresetGrid();

  Future<void> _edit(BuildContext context, TimerPreset preset) async {
    final cubit = context.read<CollectionCubit<TimerPreset>>();
    final draft = await context.sheet<TimerDraft>(
      (_) => TimerSheet(preset: preset),
    );
    if (draft == null || !context.mounted) return;
    if (draft.isDeleted) {
      context.removeWithUndo<TimerPreset>(preset, '${preset.label} deleted');
    } else {
      cubit.update(
        TimerPreset(id: preset.id, label: draft.label, seconds: draft.seconds),
      );
    }
  }

  @override
  Widget build(BuildContext context) => CollectionView<TimerPreset>(
    empty: Text(
      'Save a timer as a preset to start it with one tap.',
      style: context.text.bodyMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
    builder: (context, presets) => Card(
      child: Column(
        children: [
          for (final (i, preset) in presets.indexed) ...[
            if (i > 0) const Divider(indent: 16),
            ListTile(
              contentPadding: const EdgeInsets.only(left: 16, right: 6),
              title: Text(preset.label),
              subtitle: Text(Fmt.clock(Duration(seconds: preset.seconds))),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit ${preset.label}',
                    onPressed: () => _edit(context, preset),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Start ${preset.label}',
                    onPressed: () => context.read<CountdownsCubit>().begin(
                      preset.label,
                      Duration(seconds: preset.seconds),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
