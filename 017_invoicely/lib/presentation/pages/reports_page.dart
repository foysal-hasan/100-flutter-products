import 'package:flutter/services.dart';
import 'package:invoicely/core/core.dart';

import '../../domain/client.dart';
import '../../domain/invoice.dart';
import '../../domain/money.dart';
import '../../domain/reports.dart';
import '../../domain/work.dart';
import '../books.dart';
import '../widgets/kit.dart';
import 'client_detail_page.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  int _months = 6;

  Future<void> _export(List<InvoiceView> invoices) async {
    final business = context.readBusiness;
    final clients = context.store<Client>();
    final csv = invoicesToCsv(
      invoices,
      code: (v) => business.code(v.invoice.number),
      clientName: (id) => clients.byId(id)?.company ?? 'Removed client',
    );
    await Clipboard.setData(ClipboardData(text: csv));
    if (mounted) context.toast('Copied ${invoices.length} invoices as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final invoices = context.watchInvoices();
    final results = monthlyResults(
      context.watchAll<Payment>(),
      context.watchAll<Expense>(),
      now,
      count: _months,
    );
    final income = sumMoney(results.map((r) => r.income));
    final costs = sumMoney(results.map((r) => r.costs));
    final best =
        [for (final c in context.watchAll<Client>()) ClientSummary(c, invoices)]
            .where((s) => s.paid > 0)
            .toList()
          ..sort((a, b) => b.paid.compareTo(a.paid));
    final quarter = quarterStart(now);
    final symbol = context.business.symbol;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            tooltip: 'Copy invoices as CSV',
            onPressed: invoices.isEmpty ? null : () => _export(invoices),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: CollectionView<Invoice>(
        empty: const EmptyState(
          icon: Icons.bar_chart_rounded,
          title: 'No numbers yet',
          message: 'Reports fill in as clients pay you.',
        ),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            ChoiceChips<int>(
              values: const [3, 6, 12],
              selected: _months,
              labelOf: (m) => 'Last $m months',
              onSelected: (m) => setState(() => _months = m),
            ),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profit',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    context.money(roundCents(income - costs)),
                    style: context.text.headlineMedium,
                  ),
                  Text(
                    '${context.money(income, decimals: 0)} received, ${context.money(costs, decimals: 0)} spent',
                    style: context.text.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  BarChart(
                    highlight: results.length - 1,
                    format: (v) => symbol + Fmt.compact(v.round()),
                    points: [
                      for (final r in results)
                        ChartPoint(
                          Fmt.pattern(_months > 6 ? 'MMMMM' : 'MMM', r.month),
                          r.income,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SectionHeader('Who is late'),
            _Ageing(bands: receivables(invoices)),
            const SectionHeader('Tax to set aside'),
            ListCard(
              children: [
                InfoRow(
                  label: _quarterName(quarter),
                  value: context.money(
                    taxCollected(invoices, quarter, addMonths(quarter, 3)),
                  ),
                  strong: true,
                ),
                InfoRow(
                  label: _quarterName(addMonths(quarter, -3)),
                  value: context.money(
                    taxCollected(invoices, addMonths(quarter, -3), quarter),
                  ),
                ),
              ],
            ),
            if (best.isNotEmpty) ...[
              const SectionHeader('Best clients'),
              for (final s in best.take(5))
                _ClientBar(summary: s, share: s.paid / best.first.paid),
            ],
          ],
        ),
      ),
    );
  }

  static String _quarterName(DateTime start) =>
      'Q${(start.month - 1) ~/ 3 + 1} ${start.year}';
}

class _Ageing extends StatelessWidget {
  const _Ageing({required this.bands});

  final Map<AgeBand, double> bands;

  @override
  Widget build(BuildContext context) {
    const colors = {
      AgeBand.current: Color(0xFF3B82F6),
      AgeBand.days30: Color(0xFFF59E0B),
      AgeBand.days60: Color(0xFFEA580C),
      AgeBand.older: Color(0xFFDC2626),
    };
    final total = sumMoney(bands.values);
    if (total <= 0) {
      return const Notice(
        'Nobody owes you anything',
        icon: Icons.verified_outlined,
      );
    }
    return AppCard(
      child: Column(
        spacing: 12,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 2,
                children: [
                  for (final MapEntry(:key, :value) in bands.entries)
                    if (value > 0)
                      Expanded(
                        flex: (value / total * 1000).ceil(),
                        child: ColoredBox(color: colors[key]!),
                      ),
                ],
              ),
            ),
          ),
          for (final MapEntry(:key, :value) in bands.entries)
            Row(
              spacing: 8,
              children: [
                Icon(Icons.circle, size: 10, color: colors[key]),
                Expanded(child: Text(key.label)),
                Text(context.money(value), style: context.text.titleSmall),
              ],
            ),
        ],
      ),
    );
  }
}

class _ClientBar extends StatelessWidget {
  const _ClientBar({required this.summary, required this.share});

  final ClientSummary summary;
  final double share;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: () => context.push<void>(ClientDetailPage(id: summary.client.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        spacing: 6,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  summary.client.company,
                  style: context.text.titleSmall,
                ),
              ),
              Text(context.money(summary.paid, decimals: 0)),
            ],
          ),
          LinearProgressIndicator(
            value: share,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
    ),
  );
}
