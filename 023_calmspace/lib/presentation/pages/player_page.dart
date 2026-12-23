import 'package:calmspace/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/meditation.dart';
import '../../domain/practice.dart';
import '../../domain/practice_plan.dart';
import '../cubits/practice_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/breathing_orb.dart';
import '../widgets/practice_lifecycle.dart';
import '../widgets/scene_art.dart';
import 'reflection_page.dart';

/// Full-screen practice with timed prompts or silence.
class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key, required this.plan, this.before});

  final PracticePlan plan;

  /// Mood recorded before starting, from 1 to 5.
  final int? before;

  @override
  Widget build(BuildContext context) => BlocProvider<PracticeCubit>(
    create: (_) => PracticeCubit(plan.minutes * 60, autoStart: true),
    child: PracticeLifecycle(child: _PlayerView(plan, before)),
  );
}

class _PlayerView extends StatelessWidget {
  const _PlayerView(this.plan, this.before);

  final PracticePlan plan;
  final int? before;

  void _finish(BuildContext context) {
    final seconds = context.read<PracticeCubit>().state.elapsed;
    final minutes = (seconds / 60).round();
    if (minutes < 1) {
      context.toast('Practice for a minute to save it');
      return;
    }
    final sitting = plan.complete(
      id: newId(),
      date: DateTime.now(),
      minutes: minutes,
      before: before,
    );
    context.read<CollectionCubit<Sitting>>().add(sitting);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ReflectionPage(sittingId: sitting.id),
      ),
    );
  }

  void _onTick(BuildContext context, PracticeState state) {
    final haptics = context.read<PrefsCubit>().state.haptics;
    if (context.read<PracticeCubit>().isDone) {
      if (haptics) HapticFeedback.heavyImpact();
      _finish(context);
    } else if (haptics && (plan.timer?.pulsesAt(state.elapsed) ?? false)) {
      HapticFeedback.mediumImpact();
    }
  }

  Future<void> _leave(BuildContext context) async {
    final cubit = context.read<PracticeCubit>()..pause();
    final leave = await context.confirm(
      title: 'End this practice?',
      message: 'It will not be saved. Use Finish and save to keep it.',
      action: 'End',
    );
    if (!context.mounted) return;
    leave ? context.pop<void>() : cubit.start();
  }

  @override
  Widget build(BuildContext context) {
    final showCountdown = context.prefs.showCountdown;
    const ink = Colors.white;
    return BlocConsumer<PracticeCubit, PracticeState>(
      listenWhen: (a, b) => a.elapsed != b.elapsed,
      listener: _onTick,
      builder: (context, state) {
        final cubit = context.read<PracticeCubit>();
        final left = Duration(seconds: cubit.totalSeconds - state.elapsed);
        final step = stepAt(cubit.progress, plan.steps.length);
        final interval = plan.timer?.interval ?? 0;
        return PopScope(
          canPop: state.elapsed < 30,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _leave(context);
          },
          child: Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              foregroundColor: ink,
              title: Text(
                plan.title,
                style: context.text.titleMedium?.copyWith(color: ink),
              ),
            ),
            body: SceneArt(
              color: Color(plan.color),
              seed: plan.title.length,
              night: true,
              skyOnly: true,
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: box.maxHeight - 20,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          BreathingOrb(
                            size: box.maxHeight < 600 ? 200 : 270,
                            color: ink,
                            duration: const Duration(seconds: 4),
                            scale: state.running && state.elapsed % 8 < 4
                                ? 1
                                : 0.5,
                            child: Icon(
                              Icons.spa_rounded,
                              size: 40,
                              color: Color(plan.color),
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 600),
                            child: Text(
                              plan.steps.isEmpty
                                  ? interval == 0
                                        ? 'Rest in silence'
                                        : 'A soft pulse every $interval min'
                                  : plan.steps[step],
                              key: ValueKey(step),
                              textAlign: TextAlign.center,
                              style: context.text.headlineSmall?.copyWith(
                                color: ink,
                              ),
                            ),
                          ),
                          _Controls(
                            left: showCountdown ? Fmt.clock(left) : null,
                            onFinish: () => _finish(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.left, required this.onFinish});

  final String? left;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    const ink = Colors.white;
    final cubit = context.watch<PracticeCubit>();
    final running = cubit.state.running;
    return Column(
      children: [
        if (left != null)
          Text(
            left!,
            style: context.text.displaySmall?.copyWith(
              color: ink,
              fontWeight: FontWeight.w500,
            ),
          ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: ink,
            inactiveTrackColor: ink.withValues(alpha: 0.3),
            thumbColor: ink,
            overlayColor: ink.withValues(alpha: 0.12),
          ),
          child: Slider(value: cubit.progress, onChanged: cubit.seek),
        ),
        const SizedBox(height: Gap.sm),
        IconButton.filled(
          tooltip: running ? 'Pause' : 'Resume',
          style: IconButton.styleFrom(
            backgroundColor: ink,
            foregroundColor: Colors.black87,
            fixedSize: const Size(72, 72),
          ),
          onPressed: running ? cubit.pause : cubit.start,
          icon: Icon(
            running ? Icons.pause_rounded : Icons.play_arrow_rounded,
            size: 34,
          ),
        ),
        const SizedBox(height: Gap.md),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: ink),
          onPressed: onFinish,
          child: const Text('Finish and save'),
        ),
      ],
    );
  }
}
