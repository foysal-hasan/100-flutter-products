import 'dart:async';

import 'package:timesheet_pro/core/core.dart';

import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../cubits/timer_cubit.dart';
import '../work_context.dart';
import 'timer_sheet.dart';

const _panel = Color(0xFF0B3B38);
const _mint = Color(0xFF99E5DC);

/// The running clock. Ticks only while a timer runs.
class ClockPanel extends StatefulWidget {
  const ClockPanel({super.key});

  @override
  State<ClockPanel> createState() => _ClockPanelState();
}

class _ClockPanelState extends State<ClockPanel> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (context.read<TimerCubit>().state != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  void _discard(RunningTimer running) {
    final timer = context.read<TimerCubit>()..discard();
    context.undoable('Timer discarded', () => timer.update(running));
  }

  @override
  Widget build(BuildContext context) {
    final running = context.watch<TimerCubit>().state;
    final project = context.find<Project>(running?.projectId ?? '');
    final elapsed = running == null
        ? Duration.zero
        : DateTime.now().difference(running.startedAt);
    String two(int n) => n.toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  running == null
                      ? 'No timer running'
                      : [
                          project?.name ?? 'Tracking',
                          if (running.task.isNotEmpty) running.task,
                        ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium?.copyWith(color: _mint),
                ),
              ),
              if (running != null)
                Text(
                  'since ${Fmt.time(running.startedAt)}',
                  style: context.text.bodySmall?.copyWith(color: _mint),
                ),
            ],
          ),
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: FittedBox(
              child: Text(
                '${two(elapsed.inHours)}:${two(elapsed.inMinutes % 60)}:'
                '${two(elapsed.inSeconds % 60)}',
                style: context.text.displayLarge?.copyWith(
                  color: Colors.white,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          if (running == null)
            Text(
              'Pick a project below to start the clock.',
              style: context.text.bodyMedium?.copyWith(color: Colors.white70),
            )
          else ...[
            Text(
              running.note.isEmpty ? 'No note yet' : running.note,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyLarge?.copyWith(
                color: running.note.isEmpty ? Colors.white54 : Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.money(
                      chargeCents(elapsed, project?.rateCents ?? 0),
                    ),
                    style: context.text.titleLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Discard timer',
                  color: Colors.white70,
                  onPressed: () => _discard(running),
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
                IconButton(
                  tooltip: 'Edit timer',
                  color: Colors.white70,
                  onPressed: () => showTimerSheet(context, running: running),
                  icon: const Icon(Icons.edit_outlined),
                ),
                const SizedBox(width: 6),
                FilledButton.icon(
                  onPressed: context.switchTimer,
                  style: FilledButton.styleFrom(
                    backgroundColor: context.colors.tertiary,
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.stop_rounded),
                  label: const Text('Stop'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
