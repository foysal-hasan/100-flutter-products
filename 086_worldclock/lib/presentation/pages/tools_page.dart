import 'package:worldclock/core/core.dart';

import '../../domain/timing.dart';
import '../cubits/countdowns_cubit.dart';
import '../cubits/stopwatch_cubit.dart';
import '../widgets/ticking.dart';
import 'clock_changes_page.dart';
import 'converter_page.dart';
import 'day_night_page.dart';
import 'session_page.dart';
import 'stopwatch_page.dart';
import 'timers_page.dart';

class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tools')),
    body: Ticking(
      builder: (context, utc) {
        final watch = context.watch<StopwatchCubit>().state;
        final timers = context.watch<CountdownsCubit>().state;
        final running = timers.where((t) => t.isRunning).toList()
          ..sort((a, b) => a.endsAt!.compareTo(b.endsAt!));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Expanded(
                    child: _LiveTool(
                      icon: Icons.timer_outlined,
                      title: 'Stopwatch',
                      value: watch.isFresh
                          ? 'Ready'
                          : Fmt.clock(watch.elapsedAt(utc)),
                      caption: watch.isRunning
                          ? 'Running, lap ${watch.laps.length + 1}'
                          : watch.isFresh
                          ? 'Tap to time something'
                          : 'Paused',
                      isLive: watch.isRunning,
                      onTap: () => context.push<void>(const StopwatchPage()),
                    ),
                  ),
                  Expanded(
                    child: _LiveTool(
                      icon: Icons.hourglass_bottom_rounded,
                      title: 'Timers',
                      value: running.isEmpty
                          ? 'Ready'
                          : Fmt.clock(running.first.leftAt(utc)),
                      caption: running.isEmpty
                          ? 'Run several at once'
                          : '${running.first.label}, ${running.length} running',
                      isLive: running.isNotEmpty,
                      onTap: () => context.push<void>(const TimersPage()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  _ToolRow(
                    icon: Icons.swap_horiz_rounded,
                    title: 'Time converter',
                    subtitle: 'A time in one city, read in another',
                    onTap: () => context.push<void>(const ConverterPage()),
                  ),
                  const Divider(indent: 72),
                  _ToolRow(
                    icon: Icons.update_rounded,
                    title: 'Clock changes',
                    subtitle: 'When daylight saving starts and ends',
                    onTap: () => context.push<void>(const ClockChangesPage()),
                  ),
                  const Divider(indent: 72),
                  _ToolRow(
                    icon: Icons.brightness_4_outlined,
                    title: 'Day and night',
                    subtitle: 'Scrub daylight across the globe',
                    onTap: () => context.push<void>(const DayNightPage()),
                  ),
                ],
              ),
            ),
            const SectionHeader('Saved stopwatch runs'),
            CollectionView<StopwatchSession>(
              empty: Text(
                'Save a run from the stopwatch to compare laps later.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              builder: (context, items) {
                final sessions = [...items]
                  ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
                return Card(
                  child: Column(
                    children: [
                      for (final (i, session) in sessions.indexed) ...[
                        if (i > 0) const Divider(indent: 16),
                        ListTile(
                          title: Text(
                            session.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${Fmt.weekday(session.recordedAt)}, '
                            '${session.laps.length} '
                            '${session.laps.length == 1 ? 'lap' : 'laps'}',
                          ),
                          trailing: Text(
                            Fmt.clock(session.total),
                            style: context.text.titleMedium,
                          ),
                          onTap: () => context.push<void>(
                            SessionPage(sessionId: session.id),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    ),
  );
}

class _LiveTool extends StatelessWidget {
  const _LiveTool({
    required this.icon,
    required this.title,
    required this.value,
    required this.caption,
    required this.isLive,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final String caption;
  final bool isLive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: isLive ? context.colors.tertiary : context.colors.primary,
        ),
        const SizedBox(height: 18),
        Text(title, style: context.text.titleSmall),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: context.text.headlineMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Text(
          caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class _ToolRow extends StatelessWidget {
  const _ToolRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    leading: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, size: 22, color: context.colors.primary),
    ),
    title: Text(title),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
