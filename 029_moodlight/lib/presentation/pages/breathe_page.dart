import 'package:moodlight/core/core.dart';

import '../../domain/calm.dart';
import '../../domain/mood_entry.dart';
import '../cubits/breath_cubit.dart';
import '../widgets/mood_face.dart';

/// Guided breathing with an expanding circle.
class BreathePage extends StatelessWidget {
  const BreathePage({
    super.key,
    required this.pattern,
    required this.minutes,
    required this.before,
  });

  final BreathPattern pattern;
  final int minutes;
  final Mood before;

  @override
  Widget build(BuildContext context) => BlocProvider<BreathCubit>(
    create: (_) => BreathCubit(pattern: pattern, minutes: minutes),
    child: _BreatheView(before: before),
  );
}

class _BreatheView extends StatelessWidget {
  const _BreatheView({required this.before});

  final Mood before;

  @override
  Widget build(BuildContext context) => BlocBuilder<BreathCubit, BreathState>(
    builder: (context, state) {
      final cubit = context.read<BreathCubit>();
      return Scaffold(
        backgroundColor: Color.alphaBlend(
          context.colors.tertiary.withValues(alpha: 0.1),
          context.colors.surface,
        ),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(cubit.pattern.label),
          leading: IconButton(
            tooltip: 'End session',
            onPressed: () => context.pop<void>(),
            icon: const Icon(Icons.close_rounded),
          ),
        ),
        body: SafeArea(
          child: cubit.isDone
              ? _Done(before: before)
              : _Guide(state: state, cubit: cubit),
        ),
      );
    },
  );
}

class _Guide extends StatelessWidget {
  const _Guide({required this.state, required this.cubit});

  final BreathState state;
  final BreathCubit cubit;

  @override
  Widget build(BuildContext context) {
    final now = cubit.pattern.at(state.elapsed);
    final isLarge =
        now.step == BreathStep.inhale || now.step == BreathStep.hold;
    final isMoving =
        now.step == BreathStep.inhale || now.step == BreathStep.exhale;
    final color = context.colors.tertiary;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            state.isPaused ? 'Paused' : now.step.label,
            style: context.text.displaySmall,
          ),
          Text('${now.left}', style: context.text.headlineSmall),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: AnimatedScale(
                  duration: Duration(seconds: isMoving ? now.length : 1),
                  curve: Curves.easeInOut,
                  scale: isLarge ? 1 : 0.5,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final (size, alpha) in const [
                        (1.0, 0.14),
                        (0.78, 0.24),
                        (0.56, 0.9),
                      ])
                        FractionallySizedBox(
                          widthFactor: size,
                          heightFactor: size,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color.withValues(alpha: alpha),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Text(
            'Round ${now.round} of ${cubit.total ~/ cubit.pattern.roundSeconds}',
            style: context.text.titleMedium,
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: state.elapsed / cubit.total,
            minHeight: 8,
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 22),
          OutlinedButton.icon(
            onPressed: cubit.togglePause,
            icon: Icon(
              state.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            ),
            label: Text(state.isPaused ? 'Continue' : 'Pause'),
          ),
        ],
      ),
    );
  }
}

class _Done extends StatefulWidget {
  const _Done({required this.before});

  final Mood before;

  @override
  State<_Done> createState() => _DoneState();
}

class _DoneState extends State<_Done> {
  Mood? _after;

  Future<void> _save() async {
    final breath = context.read<BreathCubit>();
    final session = CalmSession(
      id: newId(),
      pattern: breath.pattern,
      seconds: breath.total,
      at: DateTime.now(),
      before: widget.before,
      after: _after,
    );
    final cubit = context.read<CollectionCubit<CalmSession>>();
    context.pop<void>();
    await cubit.add(session);
  }

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 72,
            color: context.colors.tertiary,
          ),
          const SizedBox(height: 16),
          Text('Well done', style: context.text.headlineLarge),
          const SizedBox(height: 6),
          Text(
            'You started out feeling ${widget.before.label.toLowerCase()}. And now?',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: 26),
          MoodPicker(
            selected: _after,
            onSelected: (mood) => setState(() => _after = mood),
          ),
          const SizedBox(height: 26),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: _save,
            child: Text(_after == null ? 'Skip and finish' : 'Finish'),
          ),
        ],
      ),
    ),
  );
}
