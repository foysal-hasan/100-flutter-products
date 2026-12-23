import 'package:stridemap/core/core.dart';

import '../../domain/run_stats.dart';
import '../widgets/metric.dart';
import '../widgets/run_context.dart';
import 'run_detail_page.dart';

/// How the best time over one distance improved.
class RecordPage extends StatelessWidget {
  const RecordPage({super.key, required this.km});

  final int km;

  @override
  Widget build(BuildContext context) {
    final history = recordHistory(context.runs, km);
    final unit = context.prefs.unit;
    if (history.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('$km km best')),
        body: EmptyState(
          icon: Icons.military_tech_outlined,
          title: 'No $km km effort yet',
          message: 'Run at least $km km to set your first time.',
        ),
      );
    }
    final best = history.last;
    final gained = history.first.seconds - best.seconds;
    return Scaffold(
      appBar: AppBar(title: Text('$km km best')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Text(
            Fmt.clock(Duration(seconds: best.seconds)),
            style: context.text.displayLarge,
          ),
          Text(
            '${unit.pace(best.pace)}, set ${Fmt.date(best.run.startedAt)}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          if (history.length > 1)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${Fmt.clock(Duration(seconds: gained))} faster since ${Fmt.dayMonth(history.first.run.startedAt)}',
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  LineChart(
                    values: [for (final e in history) e.seconds.toDouble()],
                    labels: [
                      Fmt.dayMonth(history.first.run.startedAt),
                      Fmt.dayMonth(best.run.startedAt),
                    ],
                  ),
                ],
              ),
            ),
          const SectionHeader('Every time it fell'),
          for (final (i, effort) in history.indexed.toList().reversed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InfoRow(
                leading: RunTypeBadge(effort.run.type),
                title: Fmt.clock(Duration(seconds: effort.seconds)),
                subtitle:
                    '${effort.run.title}, ${Fmt.dayMonth(effort.run.startedAt)}',
                trailing: i == 0
                    ? const Text('First')
                    : Text(
                        '-${history[i - 1].seconds - effort.seconds}s',
                        style: context.text.labelLarge?.copyWith(
                          color: context.colors.tertiary,
                        ),
                      ),
                onTap: () =>
                    context.push<void>(RunDetailPage(runId: effort.run.id)),
              ),
            ),
        ],
      ),
    );
  }
}
