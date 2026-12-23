import 'package:worldclock/core/core.dart';

import '../cubits/prefs_cubit.dart';
import '../cubits/ringer_cubit.dart';
import '../widgets/ticking.dart';

/// Opens [RingPage] above whatever is on screen when something rings.
class RingHost extends StatelessWidget {
  const RingHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<RingerCubit, Ring?>(
    listenWhen: (before, after) => before == null && after != null,
    listener: (context, ring) => context.push<void>(RingPage(ring: ring!)),
    child: child,
  );
}

class RingPage extends StatefulWidget {
  const RingPage({super.key, required this.ring});

  final Ring ring;

  @override
  State<RingPage> createState() => _RingPageState();
}

class _RingPageState extends State<RingPage>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final ringer = context.read<RingerCubit>();
    final accent = context.colors.tertiary;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF16202F),
        body: SafeArea(
          minimum: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              SizedBox.square(
                dimension: 190,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, _) => Container(
                        width: 104 + 86 * _pulse.value,
                        height: 104 + 86 * _pulse.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent.withValues(
                            alpha: 0.35 * (1 - _pulse.value),
                          ),
                        ),
                      ),
                    ),
                    CircleAvatar(
                      radius: 52,
                      backgroundColor: accent,
                      child: Icon(
                        widget.ring.alarm == null
                            ? Icons.hourglass_bottom_rounded
                            : Icons.alarm_rounded,
                        size: 48,
                        color: context.colors.onTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                widget.ring.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.headlineLarge?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Ticking(
                builder: (_, utc) => Text(
                  '${widget.ring.subtitle}, '
                  '${prefs.clock(prefs.home.timeAt(utc))}',
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge?.copyWith(
                    color: const Color(0xFFAFBBCB),
                  ),
                ),
              ),
              const Spacer(),
              if (widget.ring.alarm != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFF4A5A70)),
                    ),
                    onPressed: () {
                      ringer.snooze(Duration(minutes: prefs.snoozeMinutes));
                      context.pop<void>();
                    },
                    child: Text('Snooze ${prefs.snoozeMinutes} min'),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: context.colors.onTertiary,
                  ),
                  onPressed: () {
                    ringer.dismiss();
                    context.pop<void>();
                  },
                  child: const Text('Stop'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
