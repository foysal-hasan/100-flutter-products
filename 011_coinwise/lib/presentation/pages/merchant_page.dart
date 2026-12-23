import 'package:coinwise/core/core.dart';

import '../../domain/money.dart';
import '../books_context.dart';
import '../widgets/entry_tile.dart';
import '../widgets/period_switcher.dart';

/// Full history with one merchant or payer.
class MerchantPage extends StatelessWidget {
  const MerchantPage({super.key, required this.merchant});

  final String merchant;

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    final prefs = context.watchPreferences();
    final ledger = books.ledger.where((e) => e.title == merchant);
    final entries = ledger.latest;
    final total = sumCents(entries.map((e) => e.amount));
    final periods = prefs.periodOf(DateTime.now()).trailing(6);
    return Scaffold(
      appBar: AppBar(title: Text(merchant)),
      body: entries.isEmpty
          ? const EmptyState(
              icon: Icons.storefront_outlined,
              title: 'No entries left for this merchant',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                Row(
                  spacing: Gap.sm,
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Total',
                        value: prefs.money(total),
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: 'Average',
                        value: prefs.money(total / entries.length),
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: entries.length == 1 ? 'Visit' : 'Visits',
                        value: '${entries.length}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.xl),
                BarChart(
                  height: 150,
                  highlight: periods.length - 1,
                  format: (v) => prefs.money(v, whole: true),
                  points: [
                    for (final p in periods)
                      ChartPoint(
                        p.shortLabel,
                        sumCents(ledger.within(p).entries.map((e) => e.amount)),
                      ),
                  ],
                ),
                const SectionHeader('History'),
                for (final e in entries)
                  EntryTile(e, books: books, detail: Fmt.date(e.date)),
              ],
            ),
    );
  }
}
