import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../../domain/meeting_insights.dart';
import '../meeting_context.dart';
import '../widgets/action_tile.dart';
import 'meeting_page.dart';

/// Whether meetings are worth their time.
class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _days = 30;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Insights')),
    body: CollectionView<Meeting>(
      builder: (context, items) {
        final prefs = context.prefs;
        final now = DateTime.now();
        final data = MeetingInsights(
          items,
          from: DateTime(now.year, now.month, now.day - _days),
          to: now,
          hourlyCost: prefs.hourlyCost,
        );
        final hours = data.hoursByWeekday;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            ChoiceChips<int>(
              values: const [7, 30, 90],
              selected: _days,
              labelOf: (d) => 'Last $d days',
              onSelected: (d) => setState(() => _days = d),
            ),
            const SizedBox(height: 14),
            if (data.meetings.isEmpty)
              const EmptyState(
                icon: Icons.insights_rounded,
                title: 'Nothing to measure yet',
                message: 'Close a meeting and its numbers appear here.',
              )
            else ...[
              AppCard(
                color: context.colors.primary,
                padding: const EdgeInsets.all(20),
                child: _Headline(data: data, showCost: prefs.showCost),
              ),
              const SizedBox(height: 12),
              ListCard(
                children: [
                  _Measure(
                    label: 'Ended with a decision or action',
                    share: data.withOutcome,
                  ),
                  _Measure(label: 'Finished on time', share: data.onTime),
                  if (data.actionPunctuality case final share?)
                    _Measure(label: 'Actions done by their date', share: share),
                ],
              ),
              if (data.averageRating case final rating?) ...[
                const SizedBox(height: 12),
                AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Worth the time',
                          style: context.text.titleSmall,
                        ),
                      ),
                      RatingStars(rating, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        rating.toStringAsFixed(1),
                        style: context.text.titleMedium,
                      ),
                    ],
                  ),
                ),
              ],
              const SectionHeader('Hours by weekday'),
              AppCard(
                child: BarChart(
                  height: 140,
                  format: (v) => v == 0 ? '' : v.toStringAsFixed(1),
                  points: [
                    for (final (i, h) in hours.indexed)
                      ChartPoint(
                        Fmt.pattern('EEE', DateTime(2024, 1, i + 1)),
                        h,
                      ),
                  ],
                ),
              ),
              SectionHeader(
                prefs.showCost ? 'Most expensive' : 'Most people-hours',
              ),
              ListCard(
                children: [
                  for (final m in data.mostExpensive.take(5))
                    ListTile(
                      title: Text(m.title),
                      subtitle: Text(
                        '${minutesLabel(m.actualMinutes)} for '
                        '${countLabel(m.attendees.length, 'person', 'people')}',
                      ),
                      trailing: Text(
                        prefs.showCost
                            ? Fmt.money(
                                meetingCost(m, prefs.hourlyCost),
                                decimals: 0,
                              )
                            : minutesLabel(
                                m.actualMinutes * m.attendees.length,
                              ),
                        style: context.text.titleSmall,
                      ),
                      onTap: () =>
                          context.push<void>(MeetingPage(meetingId: m.id)),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    ),
  );
}

class _Headline extends StatelessWidget {
  const _Headline({required this.data, required this.showCost});

  final MeetingInsights data;
  final bool showCost;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.onPrimary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          minutesLabel(data.minutes),
          style: context.text.displaySmall?.copyWith(color: ink),
        ),
        Text(
          'in ${countLabel(data.meetings.length, 'meeting')}',
          style: context.text.bodyLarge?.copyWith(color: ink),
        ),
        const SizedBox(height: 14),
        Text(
          showCost
              ? '${minutesLabel(data.personMinutes)} of everyone’s time, '
                    'about ${Fmt.money(data.cost, decimals: 0)}'
              : '${minutesLabel(data.personMinutes)} of everyone’s time',
          style: context.text.titleSmall?.copyWith(color: ink),
        ),
      ],
    );
  }
}

class _Measure extends StatelessWidget {
  const _Measure({required this.label, required this.share});

  final String label;
  final double share;

  @override
  Widget build(BuildContext context) {
    final color = share >= 0.7
        ? const Color(0xFF15803D)
        : share >= 0.4
        ? const Color(0xFFD97706)
        : context.colors.error;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: context.text.titleSmall)),
              Text(Fmt.percent(share), style: context.text.titleMedium),
            ],
          ),
          LinearProgressIndicator(
            value: share,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: color,
            backgroundColor: color.withValues(alpha: 0.14),
          ),
        ],
      ),
    );
  }
}
