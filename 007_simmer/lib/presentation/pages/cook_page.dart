import 'package:simmer/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/recipe.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/timers_cubit.dart';
import '../widgets/ticker_builder.dart';
import '../widgets/timer_bar.dart';
import 'finish_page.dart';

/// Hands-free cooking: one large step at a time with timers that overlap.
class CookPage extends StatefulWidget {
  const CookPage({
    super.key,
    required this.recipe,
    required this.servings,
    this.mealId,
  });

  final Recipe recipe;
  final int servings;

  /// The planned meal that is being cooked, if any.
  final String? mealId;

  @override
  State<CookPage> createState() => _CookPageState();
}

class _CookPageState extends State<CookPage> {
  int _index = 0;

  String _timerId(int step) => '${widget.recipe.id}-$step';

  void _finish() => Navigator.of(context).pushReplacement<void, void>(
    MaterialPageRoute(
      builder: (_) => FinishPage(
        recipe: widget.recipe,
        servings: widget.servings,
        mealId: widget.mealId,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final steps = widget.recipe.steps;
    final step = steps[_index];
    final isLast = _index == steps.length - 1;
    final system = context.select((PreferencesCubit c) => c.state.system);
    final needed = widget.recipe.ingredientsIn(step);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Stop cooking',
          onPressed: () => context.pop<void>(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text('Step ${_index + 1} of ${steps.length}'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                spacing: 6,
                children: [
                  for (var i = 0; i < steps.length; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        height: 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: i <= _index
                              ? context.colors.primary
                              : context.colors.outlineVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const TimerBar(padding: EdgeInsets.symmetric(horizontal: 16)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.text,
                      style: context.text.headlineMedium?.copyWith(
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (needed.isNotEmpty) ...[
                      const SizedBox(height: Gap.xl),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final i in needed)
                            Chip(
                              label: Text.rich(
                                TextSpan(
                                  text:
                                      '${i.quantityFor(widget.servings, widget.recipe.servings, system)} ',
                                  style: TextStyle(
                                    color: context.colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: i.name.toLowerCase(),
                                      style: TextStyle(
                                        color: context.colors.onSurface,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (step.minutes > 0) ...[
                      const SizedBox(height: Gap.xxl),
                      _StepTimer(
                        id: _timerId(_index),
                        label: 'Step ${_index + 1}, ${widget.recipe.title}',
                        length: Duration(minutes: step.minutes),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (!isLast)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Next: ${steps[_index + 1].text}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Row(
                spacing: Gap.md,
                children: [
                  if (_index > 0)
                    OutlinedButton(
                      onPressed: () => setState(() => _index--),
                      child: const Text('Back'),
                    ),
                  Expanded(
                    child: FilledButton(
                      onPressed: isLast
                          ? _finish
                          : () => setState(() => _index++),
                      child: Text(isLast ? 'Finish' : 'Next step'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepTimer extends StatelessWidget {
  const _StepTimer({
    required this.id,
    required this.label,
    required this.length,
  });

  final String id;
  final String label;
  final Duration length;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<TimersCubit>();
    final timer = cubit.find(id);
    return Center(
      child: TickerBuilder(
        enabled: timer?.isRunning ?? false,
        builder: (context) {
          final now = Clock.now();
          final left = timer?.leftAt(now) ?? length;
          final running = timer?.isRunning ?? false;
          final done = timer?.isDoneAt(now) ?? false;
          return Column(
            spacing: Gap.md,
            children: [
              ProgressRing(
                size: 176,
                thickness: 14,
                color: done ? context.colors.error : context.colors.tertiary,
                value: left.inSeconds / length.inSeconds,
                child: Text(
                  done ? 'Done' : Fmt.clock(left),
                  style: context.text.headlineLarge,
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => running && !done
                    ? cubit.pause(id)
                    : cubit.start(id, label, length),
                icon: Icon(
                  running && !done
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                ),
                label: Text(
                  done
                      ? 'Run again'
                      : running
                      ? 'Pause'
                      : timer == null
                      ? 'Start timer'
                      : 'Resume',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
