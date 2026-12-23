import 'package:calmspace/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/breathing.dart';
import '../../domain/practice.dart';
import '../cubits/practice_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/breathing_orb.dart';
import '../widgets/pattern_sheet.dart';
import '../widgets/practice_lifecycle.dart';
import 'timers_page.dart';

class BreathePage extends StatefulWidget {
  const BreathePage({super.key});

  @override
  State<BreathePage> createState() => _BreathePageState();
}

class _BreathePageState extends State<BreathePage> {
  String _patternId = BreathPattern.box.id;
  int _minutes = 2;

  @override
  Widget build(BuildContext context) {
    final patterns = [
      ...BreathPattern.builtIn,
      ...context.watch<CollectionCubit<BreathPattern>>().items,
    ];
    final pattern =
        patterns.where((p) => p.id == _patternId).firstOrNull ??
        BreathPattern.box;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Breathe'),
        actions: [
          if (pattern.custom)
            IconButton(
              tooltip: 'Edit rhythm',
              onPressed: () =>
                  context.sheet<void>((_) => PatternSheet(pattern: pattern)),
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            tooltip: 'New rhythm',
            onPressed: () => context.sheet<void>((_) => const PatternSheet()),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: BlocProvider<PracticeCubit>(
        key: ValueKey((pattern, _minutes)),
        create: (_) => PracticeCubit(_minutes * 60),
        child: PracticeLifecycle(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              ChoiceChips<BreathPattern>(
                values: patterns,
                selected: pattern,
                labelOf: (p) => p.label,
                onSelected: (p) => setState(() => _patternId = p.id),
              ),
              const SizedBox(height: Gap.xl),
              _BreathGuide(pattern: pattern, minutes: _minutes),
              const SizedBox(height: Gap.xl),
              _PhaseBar(pattern),
              const SizedBox(height: Gap.lg),
              AppCard(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Length in minutes',
                        style: context.text.titleSmall,
                      ),
                    ),
                    QuantityStepper(
                      value: _minutes,
                      max: 20,
                      onChanged: (v) => setState(() => _minutes = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.md),
              AppCard(
                onTap: () => context.push<void>(const TimersPage()),
                child: Row(
                  children: [
                    Icon(Icons.timer_outlined, color: context.colors.primary),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sit in silence',
                            style: context.text.titleMedium,
                          ),
                          Text(
                            'Your own timers with interval pulses',
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreathGuide extends StatelessWidget {
  const _BreathGuide({required this.pattern, required this.minutes});

  final BreathPattern pattern;
  final int minutes;

  void _onTick(BuildContext context, PracticeState state) {
    final cubit = context.read<PracticeCubit>();
    if (cubit.isDone) {
      context.read<CollectionCubit<Sitting>>().add(
        Sitting(
          id: newId(),
          title: '${pattern.label} breathing',
          date: DateTime.now(),
          minutes: minutes,
        ),
      );
      context.toast('$minutes min added to your journey');
      cubit.reset();
      return;
    }
    final (phase, left) = pattern.at(state.elapsed);
    if (state.running &&
        left == pattern.seconds[phase.index] &&
        context.read<PrefsCubit>().state.haptics) {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<PracticeCubit, PracticeState>(
    listenWhen: (a, b) => a.elapsed != b.elapsed,
    listener: _onTick,
    builder: (context, state) {
      final cubit = context.read<PracticeCubit>();
      final (phase, left) = pattern.at(state.elapsed);
      final expanded = phase == BreathPhase.inhale || phase == BreathPhase.hold;
      return Column(
        children: [
          BreathingOrb(
            size: 250,
            scale: state.running && expanded ? 1 : 0.35,
            duration: Duration(
              seconds: pattern.seconds[phase.index].clamp(1, 12),
            ),
            child: Text(
              state.running
                  ? '$left'
                  : pattern.seconds.where((s) => s > 0).join('-'),
              style: context.text.headlineSmall?.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(
            state.running ? phase.label : pattern.benefit,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: Gap.xs),
          Text(
            '${Fmt.clock(Duration(seconds: cubit.totalSeconds - state.elapsed))} left · '
            '${pattern.breathsPerMinute.toStringAsFixed(1)} breaths a minute',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          FilledButton(
            onPressed: state.running ? cubit.pause : cubit.start,
            child: Text(state.running ? 'Pause breathing' : 'Start breathing'),
          ),
        ],
      );
    },
  );
}

/// The rhythm as proportional segments.
class _PhaseBar extends StatelessWidget {
  const _PhaseBar(this.pattern);

  final BreathPattern pattern;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 4,
    children: [
      for (final phase in BreathPhase.values)
        if (pattern.seconds[phase.index] > 0)
          Expanded(
            flex: pattern.seconds[phase.index] + 2,
            child: Column(
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: phase == BreathPhase.exhale
                        ? context.colors.tertiary
                        : context.colors.primary.withValues(
                            alpha: phase == BreathPhase.inhale ? 1 : 0.35,
                          ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${phase.name} ${pattern.seconds[phase.index]}',
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: context.text.labelSmall,
                ),
              ],
            ),
          ),
    ],
  );
}
