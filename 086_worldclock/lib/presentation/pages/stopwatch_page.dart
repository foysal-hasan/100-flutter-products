import 'dart:async';

import 'package:worldclock/core/core.dart';

import '../../domain/timing.dart';
import '../cubits/stopwatch_cubit.dart';
import '../widgets/name_sheet.dart';

class StopwatchPage extends StatefulWidget {
  const StopwatchPage({super.key});

  @override
  State<StopwatchPage> createState() => _StopwatchPageState();
}

class _StopwatchPageState extends State<StopwatchPage> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (context.read<StopwatchCubit>().state.isRunning) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _save(StopwatchState watch) async {
    final sessions = context.read<CollectionCubit<StopwatchSession>>();
    final stopwatch = context.read<StopwatchCubit>();
    final now = DateTime.now();
    final name = await context.sheet<String>(
      (_) => NameSheet(
        title: 'Save this run',
        initial: 'Run on ${Fmt.dayMonth(now)}',
      ),
    );
    if (name == null) return;
    final rest = watch.currentLapAt(now);
    sessions.add(
      StopwatchSession(
        id: newId(),
        name: name,
        recordedAt: now,
        laps: [...watch.laps, if (rest > Duration.zero) rest],
      ),
    );
    stopwatch.reset();
    if (mounted) context.toast('$name saved to your runs');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StopwatchCubit>();
    final watch = context.watch<StopwatchCubit>().state;
    final now = DateTime.now();
    final elapsed = watch.elapsedAt(now);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stopwatch'),
        actions: [
          if (!watch.isRunning && !watch.isFresh)
            TextButton(
              onPressed: () => _save(watch),
              child: const Text('Save run'),
            ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          ProgressRing(
            value: elapsed.inMilliseconds % 60000 / 60000,
            size: 216,
            thickness: 10,
            color: context.colors.tertiary,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  preciseClock(elapsed),
                  style: context.text.headlineLarge?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  watch.isFresh
                      ? 'Ready'
                      : 'Lap ${watch.laps.length + 1}  '
                            '${preciseClock(watch.currentLapAt(now))}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: watch.isFresh
                        ? null
                        : watch.isRunning
                        ? cubit.lap
                        : cubit.reset,
                    child: Text(watch.isRunning ? 'Lap' : 'Reset'),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: cubit.toggle,
                    child: Text(
                      watch.isRunning
                          ? 'Pause'
                          : watch.isFresh
                          ? 'Start'
                          : 'Resume',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: watch.laps.isEmpty
                ? Align(
                    alignment: const Alignment(0, -0.4),
                    child: Text(
                      'Laps appear here. It keeps running when you leave.',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  )
                : LapList(laps: watch.laps),
          ),
        ],
      ),
    );
  }
}

/// Laps newest first, with the fastest and slowest marked.
class LapList extends StatelessWidget {
  const LapList({super.key, required this.laps, this.shrinkWrap = false});

  final List<Duration> laps;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final stats = StopwatchSession(
      id: '',
      name: '',
      recordedAt: DateTime(2026),
      laps: laps,
    );
    final longest = laps[stats.slowest].inMilliseconds;
    return ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: EdgeInsets.symmetric(horizontal: shrinkWrap ? 0 : 20),
      itemCount: laps.length,
      itemBuilder: (context, i) {
        final index = laps.length - 1 - i;
        final tone = laps.length < 2
            ? context.colors.primary
            : index == stats.fastest
            ? const Color(0xFF12945F)
            : index == stats.slowest
            ? context.colors.tertiary
            : context.colors.primary;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              SizedBox(
                width: 60,
                child: Text('Lap ${index + 1}', style: context.text.titleSmall),
              ),
              Expanded(
                child: LinearProgressIndicator(
                  value: longest == 0
                      ? 0
                      : laps[index].inMilliseconds / longest,
                  color: tone,
                  backgroundColor: tone.withValues(alpha: 0.12),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              SizedBox(
                width: 86,
                child: Text(
                  preciseClock(laps[index]),
                  textAlign: TextAlign.end,
                  style: context.text.titleSmall?.copyWith(color: tone),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
