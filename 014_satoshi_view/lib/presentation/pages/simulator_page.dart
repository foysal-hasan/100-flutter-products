import 'package:satoshi_view/core/core.dart';

import '../../domain/plan.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';
import 'plan_form_page.dart';

/// Replays a savings plan over past prices.
class SimulatorPage extends StatefulWidget {
  const SimulatorPage({super.key});

  @override
  State<SimulatorPage> createState() => _SimulatorPageState();
}

class _SimulatorPageState extends State<SimulatorPage> {
  String _coinId = 'BTC';
  double _amount = 100;
  PlanFrequency _frequency = PlanFrequency.monthly;
  int _days = 365;

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final coin = market.coin(_coinId);
    if (coin == null) return const Scaffold();
    final money = market.money;
    final test = PlanBacktest(
      closes: coin.closes,
      amount: _amount,
      frequency: _frequency,
      days: _days,
    );
    final lead = test.value - test.lumpSumValue;
    return Scaffold(
      appBar: AppBar(title: const Text('What if I had saved?')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: Gap.sm,
              children: [
                for (final c in market.coins)
                  Semantics(
                    button: true,
                    selected: c.id == _coinId,
                    label: c.name,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _coinId = c.id),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            width: 2.5,
                            color: c.id == _coinId
                                ? context.colors.primary
                                : Colors.transparent,
                          ),
                        ),
                        child: CoinBadge(c),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            '${money.value(_amount)} of ${coin.name}, '
            '${_frequency.label.toLowerCase()}, would be worth',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Text(money.value(test.value), style: context.text.displaySmall),
          Text(
            '${money.signed(test.profit)} (${signedPercent(test.returnRate)})',
            style: context.text.titleSmall?.copyWith(
              color: trendColor(context, test.profit),
            ),
          ),
          const SizedBox(height: Gap.lg),
          LineChart(
            values: test.values,
            height: 170,
            color: Color(coin.color),
            labels: [_days == 365 ? '1 year ago' : '$_days days ago', 'Today'],
          ),
          const SizedBox(height: Gap.xl),
          Text(
            'Each purchase ${money.value(_amount)}',
            style: context.text.titleSmall,
          ),
          Slider(
            value: _amount,
            min: 10,
            max: 500,
            divisions: 49,
            label: money.value(_amount),
            onChanged: (v) => setState(() => _amount = v),
          ),
          ChoiceChips<PlanFrequency>(
            values: PlanFrequency.values,
            labelOf: (f) => f.label,
            selected: _frequency,
            onSelected: (f) => setState(() => _frequency = f),
          ),
          const SizedBox(height: Gap.sm),
          ChoiceChips<int>(
            values: const [90, 180, 365],
            labelOf: (d) => d == 365 ? '1 year' : '${d ~/ 30} months',
            selected: _days,
            onSelected: (d) => setState(() => _days = d),
          ),
          const SizedBox(height: Gap.xl),
          InfoCard(
            rows: [
              InfoRow(
                'Put in',
                '${money.value(test.invested)} in ${test.purchases} purchases',
              ),
              InfoRow('Average price', money.price(test.averagePrice)),
              InfoRow('Price today', money.price(coin.lastClose)),
              InfoRow(
                'All on day one',
                money.value(test.lumpSumValue),
                color: lead > 0 ? null : trendColor(context, 1),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          Text(
            lead >= 0
                ? 'Spreading the purchases beat buying everything on day one '
                      'by ${money.value(lead)}.'
                : 'Buying everything on day one would have made '
                      '${money.value(-lead)} more, with one bet on one day.',
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(
            onPressed: () => context.push<void>(
              PlanFormPage(coinId: _coinId, amount: _amount),
            ),
            child: const Text('Start this plan'),
          ),
          const SizedBox(height: Gap.sm),
          const Muted(
            'Past prices say nothing certain about the future.',
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
