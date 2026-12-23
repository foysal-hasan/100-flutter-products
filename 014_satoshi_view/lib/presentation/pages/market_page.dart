import 'package:satoshi_view/core/core.dart';

import '../../domain/coin.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';
import '../widgets/mood_gauge.dart';
import 'coin_page.dart';

enum _Sort {
  size('Largest'),
  gainers('Gainers'),
  losers('Losers'),
  name('A to Z');

  const _Sort(this.label);

  final String label;
}

class MarketPage extends StatefulWidget {
  const MarketPage({super.key});

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  final _search = TextEditingController();
  String _query = '';
  String? _category;
  _Sort _sort = _Sort.size;
  ChartRange _range = ChartRange.week;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() {
      _query = '';
      _category = null;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Market'),
      actions: [
        PopupMenuButton<_Sort>(
          tooltip: 'Sort coins',
          initialValue: _sort,
          onSelected: (s) => setState(() => _sort = s),
          icon: const Icon(Icons.sort_rounded),
          itemBuilder: (_) => [
            for (final s in _Sort.values)
              PopupMenuItem(value: s, child: Text(s.label)),
          ],
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Coin>(
      builder: (context, coins) {
        final market = context.watchMarket();
        final favourites = context.watchPreferences().favourites;
        double change(Coin c) => c.changeOver(_range, market.price(c.id));
        final visible =
            coins
                .where(
                  (c) =>
                      '${c.id} ${c.name}'.toLowerCase().contains(
                        _query.trim().toLowerCase(),
                      ) &&
                      (_category == null || c.category == _category),
                )
                .toList()
              ..sort(
                (a, b) => switch (_sort) {
                  _Sort.size => (b.supply * market.price(b.id)).compareTo(
                    a.supply * market.price(a.id),
                  ),
                  _Sort.gainers => change(b).compareTo(change(a)),
                  _Sort.losers => change(a).compareTo(change(b)),
                  _Sort.name => a.name.compareTo(b.name),
                },
              );
        final categories = {for (final c in coins) c.category}.toList()..sort();
        final starred = visible.where((c) => favourites.contains(c.id));
        final others = visible.where((c) => !favourites.contains(c.id));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            SearchField(
              controller: _search,
              hint: 'Search coins',
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<String?>(
              values: [null, ...categories],
              labelOf: (c) => c ?? 'All',
              selected: _category,
              onSelected: (c) => setState(() => _category = c),
            ),
            if (_query.isEmpty && _category == null) ...[
              const SizedBox(height: Gap.lg),
              MoodCard(mood: marketMood(coins, (c) => market.price(c.id))),
            ],
            if (visible.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No coins found',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final (title, group) in [
              ('Favourites', starred),
              (starred.isEmpty ? _sort.label : 'All others', others),
            ])
              if (group.isNotEmpty) ...[
                SectionHeader(
                  title,
                  padding: const EdgeInsets.only(top: 20, bottom: 6),
                  actionLabel: identical(group, starred) || starred.isEmpty
                      ? 'Change ${_range.label}'
                      : null,
                  onAction: () => setState(
                    () => _range = ChartRange
                        .values[(_range.index + 1) % ChartRange.values.length],
                  ),
                ),
                for (final c in group)
                  _CoinRow(c, market: market, range: _range),
              ],
          ],
        );
      },
    ),
  );
}

class _CoinRow extends StatelessWidget {
  const _CoinRow(this.coin, {required this.market, required this.range});

  final Coin coin;
  final Market market;
  final ChartRange range;

  @override
  Widget build(BuildContext context) {
    final price = market.price(coin.id);
    final change = coin.changeOver(range, price);
    return InkWell(
      onTap: () => context.push<void>(CoinPage(coinId: coin.id)),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            CoinBadge(coin),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coin.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Muted('${coin.id} · ${Fmt.compact(coin.supply * price)}'),
                ],
              ),
            ),
            SizedBox(
              width: 58,
              child: LineChart(
                values: coin.range(range, live: price),
                height: 30,
                fill: false,
                strokeWidth: 1.8,
                color: trendColor(context, change),
              ),
            ),
            SizedBox(
              width: 104,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      market.money.price(price),
                      style: context.text.titleSmall,
                    ),
                  ),
                  Text(
                    signedPercent(change),
                    style: context.text.bodySmall?.copyWith(
                      color: trendColor(context, change),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
