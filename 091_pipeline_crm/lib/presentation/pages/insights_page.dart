import 'package:flutter/services.dart';
import 'package:pipeline_crm/core/core.dart';

import '../../domain/deal.dart';
import '../../domain/forecast.dart';
import '../../domain/team.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/insight_parts.dart';
import '../widgets/lookups.dart';
import '../widgets/stage_color.dart';
import 'team_page.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  var _mine = false;

  void _export(List<Deal> deals) {
    final names = {
      for (final m in context.read<CollectionCubit<Member>>().items)
        m.id: m.name,
      currentMemberId: context.read<AccountCubit>().state.user?.name ?? 'You',
    };
    final companies = context.companyNames();
    Clipboard.setData(
      ClipboardData(
        text: dealsCsv(
          deals,
          company: (d) => companies[d.companyId] ?? '',
          owner: (d) => names[d.ownerId] ?? '',
        ),
      ),
    );
    context.toast('${deals.length} deals copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final deals = context
        .watch<CollectionCubit<Deal>>()
        .items
        .where((d) => !_mine || d.ownerId == currentMemberId)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        actions: [
          IconButton(
            tooltip: 'Copy deals as CSV',
            onPressed: deals.isEmpty ? null : () => _export(deals),
            icon: const Icon(Icons.file_download_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Team and targets',
              onPressed: () => context.push<void>(const TeamPage()),
              icon: const Icon(Icons.leaderboard_outlined),
            ),
          ),
        ],
      ),
      body: CollectionView<Deal>(
        builder: (context, _) {
          final months = monthlyForecast(deals, DateTime.now());
          final cycle = averageCycle(deals);
          final losses = lossBreakdown(deals);
          final sources = sourceWinRates(deals);
          final open = openValue(deals);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('Team')),
                  ButtonSegment(value: true, label: Text('My deals')),
                ],
                selected: {_mine},
                onSelectionChanged: (s) => setState(() => _mine = s.first),
              ),
              const SizedBox(height: 14),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Weighted',
                      value: context.money(weightedOpenValue(deals)),
                    ),
                  ),
                  Expanded(
                    child: StatTile(
                      label: 'Win rate',
                      value: Fmt.percent(winRate(deals)),
                    ),
                  ),
                  Expanded(
                    child: StatTile(
                      label: 'Sales cycle',
                      value: cycle == null ? '–' : '${cycle.round()} days',
                    ),
                  ),
                ],
              ),
              const SectionHeader('Forecast'),
              AppCard(child: ForecastChart(months)),
              const SectionHeader('Open pipeline by stage'),
              AppCard(
                child: Column(
                  spacing: 14,
                  children: [
                    for (final stage in DealStage.open)
                      ShareRow(
                        label:
                            '${stage.label} (${deals.where((d) => d.stage == stage).length})',
                        value: context.money(
                          openValue(deals.where((d) => d.stage == stage)),
                        ),
                        share: open == 0
                            ? 0
                            : openValue(deals.where((d) => d.stage == stage)) /
                                  open,
                        color: stage.color,
                      ),
                  ],
                ),
              ),
              const SectionHeader('Win rate by source'),
              AppCard(
                child: sources.isEmpty
                    ? const Text('No closed deals yet.')
                    : Column(
                        spacing: 14,
                        children: [
                          for (final (source, rate, closed) in sources)
                            ShareRow(
                              label: source.label,
                              value: '${Fmt.percent(rate)} of $closed',
                              share: rate,
                              color: context.colors.primary,
                            ),
                        ],
                      ),
              ),
              const SectionHeader('Why deals were lost'),
              AppCard(
                child: losses.isEmpty
                    ? const Text('No lost deals. Keep going.')
                    : LossChart(losses),
              ),
            ],
          );
        },
      ),
    );
  }
}
