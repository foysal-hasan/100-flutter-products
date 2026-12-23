import 'package:budgetbee/core/core.dart';

import '../../domain/budget.dart';
import '../../domain/envelope.dart';
import '../../domain/insights.dart';
import '../../domain/spend.dart';
import '../budget_context.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/envelope_visuals.dart';
import '../widgets/kit.dart';
import '../widgets/spend_tile.dart';

class PayeeDetailPage extends StatelessWidget {
  const PayeeDetailPage({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final key = name.trim().toLowerCase();
    final payee = payeeStats(
      context.watchAll<Spend>().where(
        (s) => s.payee.trim().toLowerCase() == key,
      ),
    ).firstOrNull;
    if (payee == null) return const GonePage(what: 'Payee');
    final envelopes = context.watchAll<Envelope>();
    final trend = spendingTrend(
      BudgetBook(envelopes: envelopes, spends: payee.spends),
      DateTime.now(),
    );
    final symbol = context.watch<PrefsCubit>().state.symbol;
    return Scaffold(
      appBar: AppBar(title: Text(payee.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Row(
            spacing: 12,
            children: [
              for (final (label, value) in [
                ('Total', context.money(payee.total, exact: false)),
                ('Average', context.money(payee.average, exact: false)),
                ('Visits', '${payee.spends.length}'),
              ])
                Expanded(
                  child: StatTile(label: label, value: value),
                ),
            ],
          ),
          const SectionHeader('Month by month'),
          BarChart(
            height: 150,
            color: honey,
            format: (v) => symbol + Fmt.compact(v.round()),
            points: [
              for (final (date, value) in trend)
                ChartPoint(Fmt.pattern('MMM', date), value),
            ],
          ),
          const SectionHeader('Every visit'),
          ListCard(
            indent: 70,
            children: [
              for (final s in payee.spends)
                SpendTile(spend: s, envelopes: envelopes, showDate: true),
            ],
          ),
        ],
      ),
    );
  }
}
