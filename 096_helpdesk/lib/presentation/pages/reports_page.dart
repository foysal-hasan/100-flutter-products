import 'package:flutter/services.dart';
import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/report.dart';
import '../../domain/ticket.dart';
import '../desk.dart';
import '../widgets/volume_chart.dart';
import 'agent_page.dart';
import 'sla_page.dart';
import '../widgets/tone.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  int _days = 7;

  Future<void> _export(Desk desk, Report report) async {
    final csv = ticketsToCsv(report.created, desk.customerName, desk.agentName);
    await Clipboard.setData(ClipboardData(text: csv));
    if (mounted) {
      context.toast('${report.created.length} tickets copied as CSV');
    }
  }

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final report = Report(
      desk.tickets,
      desk.policies,
      DateTime.now(),
      days: _days,
    );
    final compliance = report.compliance();
    String span(Duration? d) => d == null ? '-' : spanLabel(d);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: () => _export(desk, report),
            icon: const Icon(Icons.file_download_outlined),
          ),
          IconButton(
            tooltip: 'SLA targets',
            onPressed: () => context.push<void>(const SlaPage()),
            icon: const Icon(Icons.timer_outlined),
          ),
        ],
      ),
      body: CollectionView<Ticket>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            ChoiceChips<int>(
              values: const [7, 14, 30],
              selected: _days,
              labelOf: (d) => 'Last $d days',
              onSelected: (d) => setState(() => _days = d),
            ),
            const SizedBox(height: Gap.lg),
            AppCard(
              child: Row(
                spacing: Gap.xl,
                children: [
                  ProgressRing(
                    value: compliance ?? 0,
                    size: 104,
                    child: Text(
                      compliance == null ? '-' : Fmt.percent(compliance),
                      style: context.text.titleLarge,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        Text(
                          'Solved in target',
                          style: context.text.titleMedium,
                        ),
                        for (final p in Priority.values)
                          if (report.compliance(p) != null)
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    p.label,
                                    style: context.text.bodySmall,
                                  ),
                                ),
                                Text(
                                  Fmt.percent(report.compliance(p)!),
                                  style: context.text.labelLarge?.copyWith(
                                    color: context.tone(p.color),
                                  ),
                                ),
                              ],
                            ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.sm),
            Row(
              spacing: Gap.sm,
              children: [
                Expanded(
                  child: StatTile(
                    label: 'First reply',
                    caption: 'median',
                    value: span(report.medianFirstReply),
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Resolution',
                    caption: 'median',
                    value: span(report.medianResolution),
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Rating',
                    caption: 'out of 5',
                    value: report.satisfaction?.toStringAsFixed(1) ?? '-',
                  ),
                ),
              ],
            ),
            const SectionHeader('Created and solved'),
            AppCard(child: VolumeChart(report.volume)),
            const SectionHeader('By topic'),
            AppCard(
              child: Column(
                spacing: Gap.md,
                children: [
                  for (final MapEntry(:key, :value) in report.byTopic.entries)
                    _TopicBar(key, value, report.created.length),
                ],
              ),
            ),
            const SectionHeader('Solved by agent'),
            Card(
              child: Column(
                children: [
                  for (final a
                      in [...desk.agents]..sort(
                        (a, b) => report
                            .solvedBy(b.id)
                            .compareTo(report.solvedBy(a.id)),
                      ))
                    ListTile(
                      leading: Avatar(a.name, size: 34),
                      title: Text(a.name),
                      subtitle: Text(
                        report.satisfactionOf(a.id) == null
                            ? 'No ratings'
                            : 'Rated ${report.satisfactionOf(a.id)!.toStringAsFixed(1)}',
                      ),
                      trailing: Text(
                        '${report.solvedBy(a.id)}',
                        style: context.text.titleMedium,
                      ),
                      onTap: () => context.push<void>(AgentPage(id: a.id)),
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

class _TopicBar extends StatelessWidget {
  const _TopicBar(this.topic, this.count, this.total);

  final Topic topic;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Gap.md,
    children: [
      Icon(topic.icon, size: 20, color: context.colors.onSurfaceVariant),
      SizedBox(
        width: 76,
        child: Text(topic.label, style: context.text.bodyMedium),
      ),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : count / total,
            minHeight: 10,
            backgroundColor: context.colors.primary.withValues(alpha: 0.10),
          ),
        ),
      ),
      SizedBox(
        width: 24,
        child: Text(
          '$count',
          textAlign: TextAlign.end,
          style: context.text.titleSmall,
        ),
      ),
    ],
  );
}
