import 'package:stridemap/core/core.dart';

import '../../domain/run.dart';
import '../cubits/live_run_cubit.dart';
import '../widgets/metric.dart';
import '../widgets/route_map.dart';
import '../widgets/run_context.dart';
import 'run_form_page.dart';

class LiveRunPage extends StatelessWidget {
  const LiveRunPage({super.key, required this.setup, this.countdown = 0});

  final RunSetup setup;
  final int countdown;

  @override
  Widget build(BuildContext context) => BlocProvider<LiveRunCubit>(
    create: (_) => LiveRunCubit(setup: setup, countdown: countdown),
    child: const _LiveRunView(),
  );
}

class _LiveRunView extends StatelessWidget {
  const _LiveRunView();

  Future<void> _discard(BuildContext context) async {
    final discard = await context.confirm(
      title: 'Discard this run?',
      message: 'Your progress will not be saved.',
      action: 'Discard',
    );
    if (discard && context.mounted) context.pop<void>();
  }

  void _finish(BuildContext context) {
    final run = context.read<LiveRunCubit>().finish();
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => RunFormPage.finished(run)),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _discard(context);
    },
    child: BlocBuilder<LiveRunCubit, LiveRunState>(
      builder: (context, state) {
        final cubit = context.read<LiveRunCubit>();
        final lap = cubit.setup.goalKm ?? cubit.setup.route?.distanceKm ?? 5;
        return Scaffold(
          body: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        RouteMap(
                          seed: cubit.routeSeed,
                          progress: state.distanceKm % lap / lap,
                        ),
                        SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                IconButton.filledTonal(
                                  tooltip: 'Discard run',
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () => _discard(context),
                                ),
                                const Spacer(),
                                Flexible(
                                  flex: 4,
                                  child: _CueBanner(state: state, cubit: cubit),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: _Dashboard(
                      state: state,
                      cubit: cubit,
                      onFinish: () => _finish(context),
                    ),
                  ),
                ],
              ),
              if (state.countdown > 0)
                _Countdown(value: state.countdown, onSkip: cubit.skipCountdown),
            ],
          ),
        );
      },
    ),
  );
}

/// Race-the-ghost gap, else target pace guidance, else the run type.
class _CueBanner extends StatelessWidget {
  const _CueBanner({required this.state, required this.cubit});

  final LiveRunState state;
  final LiveRunCubit cubit;

  @override
  Widget build(BuildContext context) {
    final gap = cubit.ghostGap;
    final target = cubit.setup.targetPace;
    final (icon, text, good) = switch ((gap, target)) {
      (final int g, _) => (
        Icons.sports_score_rounded,
        g >= 0 ? '${g}s ahead of your best' : '${-g}s behind your best',
        g >= 0,
      ),
      (_, final int t) when state.distanceKm > 0 => () {
        final diff = (state.pace - t).round();
        return (
          Icons.speed_rounded,
          diff.abs() <= 5
              ? 'On target pace'
              : diff < 0
              ? '${-diff}s/km too fast'
              : '${diff}s/km too slow',
          diff.abs() <= 5,
        );
      }(),
      _ => (
        runTypeIcon(cubit.setup.type),
        '${cubit.setup.type.label} run',
        true,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: good ? const Color(0xFF0F766E) : const Color(0xFFB45309),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelLarge?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.state,
    required this.cubit,
    required this.onFinish,
  });

  final LiveRunState state;
  final LiveRunCubit cubit;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final unit = context.prefs.unit;
    final goal = cubit.setup.goalKm;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        children: [
          Text(
            unit.fromKm(state.distanceKm).toStringAsFixed(2),
            style: context.text.displayLarge?.copyWith(height: 1.05),
          ),
          Text(
            goal == null
                ? (unit == DistanceUnit.km ? 'kilometres' : 'miles')
                : 'of ${unit.distance(goal)}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (goal != null) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (state.distanceKm / goal).clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
          ],
          const SizedBox(height: 16),
          MetricGrid(
            metrics: [
              Metric(
                label: 'Time',
                value: Fmt.clock(Duration(seconds: state.seconds)),
              ),
              Metric(
                label: 'Pace /${unit.label}',
                value: unit.paceValue(state.pace),
              ),
              Metric(
                label: 'Last kilometre',
                value: state.splits.isEmpty
                    ? '--:--'
                    : formatPace(state.splits.last.toDouble()),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: cubit.togglePause,
                  icon: Icon(
                    state.isRunning
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  label: Text(state.isRunning ? 'Pause' : 'Resume'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: state.distanceKm > 0 ? onFinish : null,
                  icon: const Icon(Icons.flag_rounded),
                  label: const Text('Finish'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.value, required this.onSkip});

  final int value;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: Material(
      color: context.colors.primary,
      child: InkWell(
        onTap: onSkip,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$value',
              style: context.text.displayLarge?.copyWith(
                fontSize: 180,
                height: 1,
                color: context.colors.onPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap to start now',
              style: context.text.titleMedium?.copyWith(
                color: context.colors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
