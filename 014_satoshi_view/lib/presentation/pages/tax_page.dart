import 'package:satoshi_view/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/ledger.dart';
import '../../domain/tax_report.dart';
import '../cubits/preferences_cubit.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';
import 'tx_page.dart';

/// Realised gains and income per year.
class TaxPage extends StatefulWidget {
  const TaxPage({super.key});

  @override
  State<TaxPage> createState() => _TaxPageState();
}

class _TaxPageState extends State<TaxPage> {
  late int _year = DateTime.now().year;

  Future<void> _pickMethod(CostMethod current) async {
    final cubit = context.read<PreferencesCubit>();
    final method = await pickOption<CostMethod>(
      context,
      title: 'Which coins are sold first?',
      values: CostMethod.values,
      selected: current,
      labelOf: (m) => m.label,
      detailOf: (m) => m.help,
    );
    if (method != null) cubit.set(method: method);
  }

  @override
  Widget build(BuildContext context) {
    final ledger = context.watchLedger();
    final money = context.watchMarket().money;
    final report = TaxReport(ledger, _year);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tax report'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: report.disposals.isEmpty
                ? null
                : () async {
                    await Clipboard.setData(
                      ClipboardData(text: report.toCsv()),
                    );
                    if (context.mounted) {
                      context.toast(
                        '${report.disposals.length} rows copied as CSV',
                      );
                    }
                  },
            icon: const Icon(Icons.copy_all_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          ChoiceChips<int>(
            values: reportYears(ledger, DateTime.now().year),
            selected: _year,
            onSelected: (y) => setState(() => _year = y),
          ),
          const SizedBox(height: Gap.xl),
          const Muted('Realised gain'),
          Text(
            money.signed(report.gain),
            style: context.text.displaySmall?.copyWith(
              color: trendColor(context, report.gain),
            ),
          ),
          const SizedBox(height: Gap.lg),
          InfoCard(
            rows: [
              InfoRow('Proceeds', money.value(report.proceeds)),
              InfoRow('Cost', money.value(report.cost)),
              InfoRow('Held under a year', money.signed(report.shortTermGain)),
              InfoRow('Held over a year', money.signed(report.longTermGain)),
              InfoRow('Income from rewards', money.value(report.income)),
            ],
          ),
          const SizedBox(height: Gap.md),
          PickerRow(
            label: 'Method',
            value: ledger.method.label,
            leading: const Icon(Icons.layers_outlined, size: 20),
            onTap: () => _pickMethod(ledger.method),
          ),
          SectionHeader('${report.disposals.length} disposals'),
          if (report.disposals.isEmpty)
            const Muted('You sold or spent nothing in this year.'),
          for (final d in report.disposals)
            InkWell(
              onTap: () => context.push<void>(TxPage(txId: d.txId)),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    CoinBadge(context.watchMarket().coin(d.coinId), size: 38),
                    const SizedBox(width: Gap.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            coinAmount(d.amount, d.coinId),
                            style: context.text.titleSmall,
                          ),
                          Muted(
                            '${Fmt.date(d.acquired)} to '
                            '${Fmt.date(d.disposed)}',
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          money.signed(d.gain),
                          style: context.text.titleSmall?.copyWith(
                            color: trendColor(context, d.gain),
                          ),
                        ),
                        Muted(d.isLongTerm ? 'Long term' : 'Short term'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: Gap.lg),
          const Muted(
            'An overview, not tax advice. Rules differ between countries.',
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}
