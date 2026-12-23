import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import '../../domain/screener.dart';
import '../market_context.dart';
import '../widgets/change_text.dart';
import '../widgets/screener_sheet.dart';
import '../widgets/stock_row.dart';

/// Search and screener over the whole exchange.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final _search = TextEditingController();
  Screener _screener = const Screener();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters(List<String> sectors) async {
    final next = await context.sheet<Screener>(
      (_) => ScreenerSheet(initial: _screener, sectors: sectors),
    );
    if (next != null && mounted) setState(() => _screener = next);
  }

  void _sector(String? sector) => setState(
    () => _screener = Screener(
      query: _screener.query,
      sectors: sector == null ? const {} : {sector},
      maxPrice: _screener.maxPrice,
      onlyProfitable: _screener.onlyProfitable,
      onlyDividends: _screener.onlyDividends,
      nearLow: _screener.nearLow,
      sort: _screener.sort,
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Discover')),
    body: CollectionView<Stock>(
      builder: (context, _) {
        final stocks = context.watchMarket().values;
        final sectors = {for (final s in stocks) s.sector}.toList()..sort();
        final results = _screener.apply(stocks);
        final byYield = _screener.sort == ScreenerSort.dividend;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                spacing: Gap.sm,
                children: [
                  Expanded(
                    child: SearchField(
                      controller: _search,
                      hint: 'Symbol, company or sector',
                      onChanged: (v) =>
                          setState(() => _screener = _screener.withQuery(v)),
                    ),
                  ),
                  Badge.count(
                    count: _screener.activeCount,
                    isLabelVisible: _screener.activeCount > 0,
                    child: IconButton.outlined(
                      tooltip: 'Screener',
                      onPressed: () => _openFilters(sectors),
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),
            ),
            ChoiceChips<String?>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              values: [null, ...sectors],
              labelOf: (s) => s ?? 'All',
              selected: _screener.sectors.length == 1
                  ? _screener.sectors.first
                  : null,
              onSelected: _sector,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Expanded(child: Caption('${results.length} stocks')),
                  Caption(_screener.sort.label),
                ],
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? EmptyState(
                      icon: Icons.filter_alt_off_outlined,
                      title: 'No matches',
                      message: 'No stock meets all of these conditions.',
                      actionLabel: 'Clear filters',
                      onAction: () {
                        _search.clear();
                        setState(() => _screener = const Screener());
                      },
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const Divider(indent: 68),
                      itemBuilder: (_, i) => StockRow(
                        results[i],
                        trailing: byYield
                            ? Caption(
                                'Yield ${Fmt.percent(results[i].dividendYield, decimals: 1)}',
                              )
                            : null,
                      ),
                    ),
            ),
          ],
        );
      },
    ),
  );
}
