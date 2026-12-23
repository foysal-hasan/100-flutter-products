import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../../domain/plan.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/timer_cubit.dart';
import '../widgets/task_picker.dart';
import '../widgets/timer_controls.dart';
import '../widgets/timer_face.dart';
import '../widgets/visuals.dart';
import 'breathe_page.dart';
import 'focus_mode_page.dart';
import 'focus_settings_page.dart';
import 'presets_page.dart';

class TimerPage extends StatelessWidget {
  const TimerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final onBreak = context.select((TimerCubit c) => !c.state.isFocus);
    return Scaffold(
      appBar: AppBar(
        title: const Text('FocusDial'),
        actions: [
          IconButton(
            tooltip: 'Full screen',
            onPressed: () => context.push<void>(const FocusModePage()),
            icon: const Icon(Icons.fullscreen_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const FocusSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          const _PresetRow(),
          const SizedBox(height: Gap.lg),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300, maxHeight: 300),
              child: const TimerFace(adjustable: true),
            ),
          ),
          const SizedBox(height: Gap.lg),
          if (onBreak) const _BreatheHint() else const _LinkedTask(),
          const SizedBox(height: Gap.lg),
          const TimerControls(),
          const SizedBox(height: Gap.xl),
          const _TodayCard(),
        ],
      ),
    );
  }
}

class _PresetRow extends StatelessWidget {
  const _PresetRow();

  Future<void> _select(BuildContext context, TimerPreset preset) async {
    final timer = context.read<TimerCubit>();
    final state = timer.state;
    if (!state.untouched && preset.id != state.preset.id) {
      final confirmed = await context.confirm(
        title: 'Switch to ${preset.name}?',
        message: 'The current phase is discarded.',
        action: 'Switch',
      );
      if (!confirmed) return;
    }
    timer.selectPreset(preset);
  }

  @override
  Widget build(BuildContext context) {
    final presets = context.watch<CollectionCubit<TimerPreset>>().state.items;
    final current = context.select((TimerCubit c) => c.state.preset.id);
    return Row(
      children: [
        Expanded(
          child: ChoiceChips<String>(
            values: [for (final p in presets) p.id],
            selected: current,
            labelOf: (id) => presets.firstWhere((p) => p.id == id).name,
            onSelected: (id) =>
                _select(context, presets.firstWhere((p) => p.id == id)),
          ),
        ),
        IconButton(
          tooltip: 'Manage rhythms',
          onPressed: () => context.push<void>(const PresetsPage()),
          icon: const Icon(Icons.tune_rounded),
        ),
      ],
    );
  }
}

class _LinkedTask extends StatelessWidget {
  const _LinkedTask();

  Future<void> _pick(BuildContext context) async {
    final timer = context.read<TimerCubit>();
    final picked = await pickTask(context);
    if (picked != null) timer.linkTask(picked.$1);
  }

  @override
  Widget build(BuildContext context) {
    final id = context.select((TimerCubit c) => c.state.taskId);
    final task = context.watch<CollectionCubit<FocusTask>>().byId(id ?? '');
    final project = context.projectOf(id);
    final spent = context
        .watch<CollectionCubit<FocusSession>>()
        .state
        .items
        .where((s) => s.taskId == id && s.completed)
        .length;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      onTap: () => _pick(context),
      child: Row(
        children: [
          Icon(
            task == null ? Icons.add_link_rounded : Icons.adjust_rounded,
            color: task == null
                ? context.muted
                : Color(project?.color ?? 0xFF94A3B8),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task?.title ?? 'Link a task',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Text(
                  task == null
                      ? 'See where your time goes'
                      : '${project?.name ?? 'No project'}, $spent of ${task.estimate} sessions',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(color: context.muted),
                ),
              ],
            ),
          ),
          Icon(Icons.unfold_more_rounded, color: context.muted),
        ],
      ),
    );
  }
}

class _BreatheHint extends StatelessWidget {
  const _BreatheHint();

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
    onTap: () => context.push<void>(const BreathePage()),
    child: Row(
      children: [
        const Icon(Icons.air_rounded, color: restColor),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Breathe for a minute', style: context.text.titleMedium),
              Text(
                'A slow rhythm to rest your eyes',
                style: context.text.bodySmall?.copyWith(color: context.muted),
              ),
            ],
          ),
        ),
        Icon(Icons.chevron_right_rounded, color: context.muted),
      ],
    ),
  );
}

/// Progress towards the daily goal and the next planned block.
class _TodayCard extends StatelessWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final goal = context.select((PrefsCubit c) => c.state.dailyGoal);
    final sessions = context.watch<CollectionCubit<FocusSession>>().state.items;
    final today = minutesOn(sessions, now);
    final blocks = blocksOn(
      context.watch<CollectionCubit<PlanBlock>>().state.items,
      now,
    );
    final done = roundsDone(blocks, sessions);
    final next = blocks
        .where(
          (b) => done[b.id]! < b.rounds && b.end > now.hour * 60 + now.minute,
        )
        .firstOrNull;
    final task = next == null
        ? null
        : context.watch<CollectionCubit<FocusTask>>().byId(next.taskId);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${formatMinutes(today)} today',
                  style: context.text.titleMedium,
                ),
              ),
              Text(
                today >= goal
                    ? 'Goal reached'
                    : '${formatMinutes(goal - today)} to go',
                style: context.text.labelLarge?.copyWith(color: context.muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: (today / goal).clamp(0, 1),
            minHeight: 7,
            borderRadius: BorderRadius.circular(7),
            backgroundColor: context.colors.outlineVariant,
          ),
          if (next != null && task != null) ...[
            const SizedBox(height: 14),
            InkWell(
              onTap: () => AppShell.goTo(context, 1),
              child: Row(
                children: [
                  Icon(Icons.event_rounded, size: 18, color: context.muted),
                  const SizedBox(width: Gap.sm),
                  Expanded(
                    child: Text(
                      'Next at ${formatClock(next.start)}: ${task.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
