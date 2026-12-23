import 'package:flutter/services.dart';
import 'package:worldclock/core/core.dart';

import '../../domain/timing.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import '../widgets/name_sheet.dart';
import 'stopwatch_page.dart';

class SessionPage extends StatelessWidget {
  const SessionPage({super.key, required this.sessionId});

  final String sessionId;

  Future<void> _rename(BuildContext context, StopwatchSession session) async {
    final cubit = context.read<CollectionCubit<StopwatchSession>>();
    final name = await context.sheet<String>(
      (_) => NameSheet(title: 'Rename run', initial: session.name),
    );
    if (name != null) cubit.update(session.renamed(name));
  }

  Future<void> _copy(BuildContext context, StopwatchSession session) async {
    await Clipboard.setData(ClipboardData(text: session.toCsv()));
    if (context.mounted) context.toast('Laps copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final session = context.select(
      (CollectionCubit<StopwatchSession> c) =>
          c.state.items.where((s) => s.id == sessionId).firstOrNull,
    );
    if (session == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.timer_off_outlined,
          title: 'This run was deleted',
        ),
      );
    }
    final spread =
        session.laps[session.slowest] - session.laps[session.fastest];
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: () => _copy(context, session),
            icon: const Icon(Icons.copy_rounded),
          ),
          IconButton(
            tooltip: 'Rename run',
            onPressed: () => _rename(context, session),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete run',
            onPressed: () => context
              ..removeWithUndo<StopwatchSession>(
                session,
                '${session.name} deleted',
              )
              ..pop<void>(),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Text(session.name, style: context.text.headlineMedium),
          Text(
            '${Fmt.weekday(session.recordedAt)}, '
            '${context.prefs.clock(session.recordedAt)}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Text(preciseClock(session.total), style: context.text.displayMedium),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                FactRow('Average lap', preciseClock(session.average)),
                FactRow(
                  'Fastest',
                  '${preciseClock(session.laps[session.fastest])}, '
                      'lap ${session.fastest + 1}',
                ),
                FactRow(
                  'Slowest',
                  '${preciseClock(session.laps[session.slowest])}, '
                      'lap ${session.slowest + 1}',
                ),
                FactRow('Spread', preciseClock(spread)),
              ],
            ),
          ),
          if (session.laps.length > 1) ...[
            const SectionHeader('Pace by lap'),
            LineChart(
              values: [
                for (final lap in session.laps) lap.inMilliseconds / 1000,
              ],
              height: 120,
              color: context.colors.tertiary,
              labels: [for (var i = 1; i <= session.laps.length; i++) '$i'],
            ),
          ],
          const SectionHeader('Laps'),
          LapList(laps: session.laps, shrinkWrap: true),
        ],
      ),
    );
  }
}
