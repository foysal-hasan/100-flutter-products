import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import '../../domain/watchlist.dart';
import '../market_context.dart';
import '../widgets/change_text.dart';
import '../widgets/stock_row.dart';
import 'activity_page.dart';
import 'stock_page.dart';
import 'tickerly_settings_page.dart';
import 'watchlist_page.dart';

class MarketsPage extends StatefulWidget {
  const MarketsPage({super.key});

  @override
  State<MarketsPage> createState() => _MarketsPageState();
}

class _MarketsPageState extends State<MarketsPage> {
  String? _listId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('tickerly_'),
      actions: [
        const ActivityButton(),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const TickerlySettingsPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Stock>(
      builder: (context, _) {
        final market = context.watchMarket();
        final stocks = market.values.toList();
        final lists = context.watchLists();
        final selected =
            lists.where((l) => l.id == _listId).firstOrNull ??
            lists.firstOrNull;
        final movers = [...stocks]
          ..sort((a, b) => b.dayChange.abs().compareTo(a.dayChange.abs()));
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _IndexHeader(stocks),
            SizedBox(
              height: 74,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: movers.take(8).length,
                separatorBuilder: (_, _) => const VerticalDivider(width: 28),
                itemBuilder: (context, i) => InkWell(
                  onTap: () =>
                      context.push<void>(StockPage(symbol: movers[i].id)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(movers[i].id, style: context.text.labelMedium),
                      ChangeText(movers[i].dayChange),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: ChoiceChips<Watchlist?>(
                      values: lists,
                      labelOf: (l) => l?.name ?? '',
                      selected: selected,
                      onSelected: (l) => setState(() => _listId = l?.id),
                    ),
                  ),
                  IconButton(
                    tooltip: 'New watchlist',
                    onPressed: () async {
                      final id = await context.push<String>(
                        const WatchlistPage(),
                      );
                      if (id != null && mounted) setState(() => _listId = id);
                    },
                    icon: const Icon(Icons.playlist_add_rounded),
                  ),
                ],
              ),
            ),
            if (selected == null)
              const EmptyState(
                icon: Icons.star_outline_rounded,
                title: 'No watchlists',
                message: 'Create one to follow the stocks you care about.',
              )
            else ...[
              if (selected.symbols.isEmpty)
                EmptyState(
                  icon: Icons.star_outline_rounded,
                  title: '${selected.name} is empty',
                  message: 'Star a stock on its page to add it here.',
                  actionLabel: 'Browse stocks',
                  onAction: () => AppShell.goTo(context, 1),
                ),
              for (final symbol in selected.symbols)
                if (market[symbol] case final stock?) ...[
                  StockRow(stock),
                  const Divider(indent: 68),
                ],
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextButton.icon(
                  onPressed: () =>
                      context.push<void>(WatchlistPage(listId: selected.id)),
                  icon: const Icon(Icons.tune_rounded, size: 19),
                  label: Text('Edit ${selected.name}'),
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}

/// Exchange-wide index with its curve over three months.
class _IndexHeader extends StatelessWidget {
  const _IndexHeader(this.stocks);

  final List<Stock> stocks;

  @override
  Widget build(BuildContext context) {
    final index = marketIndex(stocks, ChartRange.quarter);
    if (index.length < 2) return const SizedBox.shrink();
    final day = index.last / index[index.length - 2] - 1;
    final up = stocks.where((s) => s.dayChange > 0).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Caption('Ticker 16 index'),
                Text(
                  Fmt.number(index.last, decimals: 1),
                  style: context.text.headlineMedium,
                ),
                ChangeText(day, prefix: 'Today '),
                Caption('$up up, ${stocks.length - up} down'),
              ],
            ),
          ),
          SizedBox(
            width: 170,
            child: LineChart(
              values: index,
              height: 72,
              color: changeColor(context, changeOver(index)),
            ),
          ),
        ],
      ),
    );
  }
}
