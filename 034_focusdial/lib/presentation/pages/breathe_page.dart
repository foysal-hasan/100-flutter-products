import 'package:focusdial/core/core.dart';

import '../cubits/timer_cubit.dart';
import '../widgets/visuals.dart';

/// Guided breathing: in for 4 seconds, hold for 4, out for 6.
class BreathePage extends StatefulWidget {
  const BreathePage({super.key});

  @override
  State<BreathePage> createState() => _BreathePageState();
}

class _BreathePageState extends State<BreathePage>
    with SingleTickerProviderStateMixin {
  static const _cycle = Duration(seconds: 14);

  late final _breath = AnimationController(vsync: this, duration: _cycle)
    ..repeat();

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  /// Label and circle size, 0 to 1, at [seconds] into the cycle.
  (String, double) _at(double seconds) => switch (seconds) {
    < 4 => ('Breathe in', Curves.easeInOut.transform(seconds / 4)),
    < 8 => ('Hold', 1),
    _ => ('Breathe out', 1 - Curves.easeInOut.transform((seconds - 8) / 6)),
  };

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          timer.isFocus
              ? 'Breathe'
              : '${Fmt.clock(timer.display)} of rest left',
        ),
      ),
      body: AnimatedBuilder(
        animation: _breath,
        builder: (context, _) {
          final (label, size) = _at(_breath.value * _cycle.inSeconds);
          return LayoutBuilder(
            builder: (context, box) {
              final full = box.biggest.shortestSide * 0.86;
              return Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    for (final (scale, alpha) in const [
                      (1.0, 0.10),
                      (0.8, 0.16),
                      (0.6, 0.30),
                    ])
                      Container(
                        width: full * scale * (0.45 + 0.55 * size),
                        height: full * scale * (0.45 + 0.55 * size),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: restColor.withValues(alpha: alpha),
                        ),
                      ),
                    Text(label, style: context.text.headlineMedium),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
