import 'package:flutter/services.dart';
import 'package:posly/core/core.dart';

import '../../domain/item.dart';
import '../../domain/report.dart';
import '../../domain/sale.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/ticket_parts.dart';
import '../widgets/tone_pill.dart';
import 'drawer_page.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  var _range = ReportRange.week;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Reports'),
      actions: [
        IconButton(
          tooltip: 'Cash drawer',
          onPressed: () => context.push<void>(const DrawerPage()),
          icon: const Icon(Icons.savings_outlined),
        ),
        IconButton(
          tooltip: 'Copy sales as CSV',
          onPressed: () {
            final sales = SalesReport.of(
              _range,
              context.read<CollectionCubit<Sale>>().items,
              DateTime.now(),
            ).sales;
            Clipboard.setData(ClipboardData(text: salesCsv(sales)));
            context.toast('${plural(sales.length, 'sale')} copied as CSV');
          },
          icon: const Icon(Icons.file_download_outlined),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: CollectionView<Sale>(
      builder: (context, sales) {
        final now = DateTime.now();
        final report = SalesReport.of(_range, sales, now);
        final before = SalesReport.before(_range, sales, now);
        final top = report.topItems.take(6).toList();
        final categories = report.byCategory(
          context.watch<CollectionCubit<Item>>().items,
        );
        final categoryTotal = categories.fold<int>(0, (s, c) => s + c.$2);
        final paid = PaymentMethod.values.fold<int>(
          0,
          (s, m) => s + report.totalFor(m),
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          children: [
            SegmentedButton<ReportRange>(
              showSelectedIcon: false,
              segments: [
                for (final r in ReportRange.values)
                  ButtonSegment(value: r, label: Text(r.label)),
              ],
              selected: {_range},
              onSelectionChanged: (s) => setState(() => _range = s.first),
            ),
            const SizedBox(height: 16),
            _Headline(report: report, before: before, range: _range),
            const SizedBox(height: 14),
            AppCard(child: _trend(context, report, now)),
            const SizedBox(height: 12),
            Row(
              spacing: 10,
              children: [
                for (final (label, value) in [
                  ('Sales', '${report.sales.length}'),
                  ('Average', context.money(report.averageCents)),
                  ('Tips', context.money(report.tipCents)),
                ])
                  Expanded(
                    child: StatTile(label: label, value: value),
                  ),
              ],
            ),
            if (report.sales.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Muted('No sales in this period.', center: true),
              )
            else ...[
              const SectionHeader('Best sellers'),
              AppCard(
                child: Column(
                  spacing: 14,
                  children: [
                    for (final (name, units, cents) in top)
                      ShareRow(
                        label: name,
                        value: '$units · ${context.money(cents)}',
                        share: units / top.first.$2,
                      ),
                  ],
                ),
              ),
              const SectionHeader('Categories'),
              AppCard(
                child: Column(
                  spacing: 14,
                  children: [
                    for (final (name, cents) in categories)
                      ShareRow(
                        label: name,
                        value: context.money(cents),
                        share: cents / categoryTotal,
                        color: context.legible(itemColor(name)),
                      ),
                  ],
                ),
              ),
              const SectionHeader('Payments'),
              AppCard(
                child: Column(
                  spacing: 14,
                  children: [
                    for (final m in PaymentMethod.values)
                      ShareRow(
                        label: m.label,
                        value: context.money(report.totalFor(m)),
                        share: paid == 0 ? 0 : report.totalFor(m) / paid,
                        color: context.colors.tertiary,
                      ),
                  ],
                ),
              ),
              const SectionHeader('Team'),
              RowGroup(
                children: [
                  for (final (name, count, cents) in report.byStaff)
                    InfoTile(
                      leading: Avatar(name, size: 38),
                      title: name,
                      subtitle: plural(count, 'sale'),
                      trailing: Text(
                        context.money(cents),
                        style: context.text.titleSmall,
                      ),
                    ),
                ],
              ),
              const SectionHeader('Summary'),
              RowGroup(
                children: [
                  DetailRow('Tax collected', context.money(report.taxCents)),
                  DetailRow(
                    'Discounts given',
                    context.money(report.discountCents),
                  ),
                  DetailRow('Refunds', context.money(report.refundCents)),
                ],
              ),
            ],
          ],
        );
      },
    ),
  );

  Widget _trend(BuildContext context, SalesReport report, DateTime now) {
    if (_range == ReportRange.month) {
      return LineChart(
        height: 140,
        values: [for (final (_, cents) in report.byDay(now, 30)) cents / 100],
        labels: [Fmt.dayMonth(now.subtract(const Duration(days: 29))), 'Today'],
      );
    }
    final points = _range == ReportRange.today
        ? [
            for (final (hour, cents) in report.byHour)
              ChartPoint('$hour', cents / 100),
          ]
        : [
            for (final (day, cents) in report.byDay(now, 7))
              ChartPoint(Fmt.pattern('EEE', day), cents / 100),
          ];
    if (points.isEmpty) {
      return const SizedBox(
        height: 100,
        child: Center(child: Text('No sales yet today')),
      );
    }
    return BarChart(
      height: 160,
      points: points,
      format: (v) => v == 0 ? '' : Fmt.compact(v.round()),
      highlight: _range == ReportRange.week ? 6 : null,
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({
    required this.report,
    required this.before,
    required this.range,
  });

  final SalesReport report;
  final SalesReport before;
  final ReportRange range;

  @override
  Widget build(BuildContext context) {
    final change = before.netCents == 0
        ? null
        : (report.netCents - before.netCents) / before.netCents;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.money(report.netCents), style: context.text.displaySmall),
        const SizedBox(height: 4),
        Row(
          spacing: 8,
          children: [
            if (change != null)
              TonePill(
                '${change >= 0 ? '+' : '−'}${Fmt.percent(change.abs())}',
                icon: change >= 0
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                color: change >= 0
                    ? const Color(0xFF059669)
                    : const Color(0xFFDC2626),
              ),
            Expanded(
              child: Muted(
                range == ReportRange.today
                    ? 'compared with yesterday'
                    : 'compared with the ${range.days} days before',
                maxLines: 1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
