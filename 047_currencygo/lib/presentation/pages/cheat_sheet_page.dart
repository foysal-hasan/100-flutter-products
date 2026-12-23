import 'dart:math' as math;

import 'package:currencygo/core/core.dart';

import '../../domain/currency.dart';
import '../travel_context.dart';
import '../widgets/bits.dart';

/// Offline price table, head-maths shortcut and tipping custom.
class CheatSheetPage extends StatelessWidget {
  const CheatSheetPage({super.key, required this.local, required this.home});

  final String local;
  final String home;

  /// Friendly local prices from roughly one to five hundred home units.
  static List<double> amounts(double rate) {
    final start = math.pow(10, (math.log(rate) / math.ln10).round());
    return [
      for (final step in [1, 2, 5, 10, 20, 50, 100, 200, 500])
        step * start.toDouble(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    context.watchCurrencies();
    final from = context.currency(local);
    final to = context.currency(home);
    if (from == null || to == null) return const Scaffold();
    final rate = to.convert(1, from);
    final rule = MentalRule.forRate(rate);
    return Scaffold(
      appBar: AppBar(title: Text('${from.region} cheat sheet')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF064E3B),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'In your head',
                  style: context.text.labelLarge?.copyWith(
                    color: const Color(0xFFFCD34D),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  rule.text,
                  style: context.text.headlineMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  rule.error.abs() < 0.001
                      ? 'Exact at today\'s rate'
                      : 'Shows prices ${Fmt.percent(rule.error.abs(), decimals: 1)} '
                            'too ${rule.error > 0 ? 'high' : 'low'}',
                  style: context.text.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          AppCard(
            child: Column(
              children: [
                for (final (i, amount) in amounts(rate).indexed) ...[
                  if (i > 0) const Divider(),
                  InfoRow(
                    from.format(amount),
                    to.format(from.convert(amount, to)),
                    strong: true,
                  ),
                ],
              ],
            ),
          ),
          const SectionHeader('Tipping'),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                IconBadge(
                  Icons.volunteer_activism_outlined,
                  color: context.colors.primary,
                ),
                Expanded(
                  child: Text(from.tipping, style: context.text.bodyLarge),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
