import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import '../../domain/order.dart';
import '../../domain/watchlist.dart';
import '../cubits/preferences_cubit.dart';
import '../market_context.dart';
import '../widgets/range_selector.dart';
import '../widgets/change_text.dart';
import '../widgets/price_chart.dart';
import '../widgets/stock_sections.dart';
import 'alert_sheet.dart';
import 'compare_page.dart';
import 'ticket_page.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key, required this.symbol});

  final String symbol;

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  ChartRange _range = ChartRange.quarter;
  Candle? _scrubbed;

  Future<void> _pickLists() =>
      context.sheet<void>((context) => _WatchlistPicker(symbol: widget.symbol));

  @override
  Widget build(BuildContext context) {
    final stock = context.watchMarket()[widget.symbol];
    if (stock == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Stock not found',
        ),
      );
    }
    final prefs = context.watchPreferences();
    final owned = context.watchPortfolio().availableSharesOf(stock.id);
    final isWatched = context.watchLists().any((l) => l.contains(stock.id));
    final candles = stock.range(_range);
    final shown = _scrubbed ?? candles.last;
    final change = candles.first.close == 0
        ? 0.0
        : shown.close / candles.first.close - 1;
    final average = movingAverage([for (final c in stock.candles) c.close], 20);
    void trade(OrderSide side) =>
        context.push<void>(TicketPage(symbol: stock.id, side: side));
    return Scaffold(
      appBar: AppBar(
        title: Text(stock.id),
        actions: [
          IconButton(
            tooltip: 'Set a price alert',
            onPressed: () => context.sheet<void>((_) => AlertSheet(stock)),
            icon: const Icon(Icons.add_alert_outlined),
          ),
          IconButton(
            tooltip: 'Compare',
            onPressed: () => context.push<void>(ComparePage(first: stock.id)),
            icon: const Icon(Icons.ssid_chart_rounded),
          ),
          IconButton(
            tooltip: 'Watchlists',
            onPressed: _pickLists,
            icon: Icon(
              isWatched ? Icons.star_rounded : Icons.star_outline_rounded,
              color: isWatched ? const Color(0xFFE5A83B) : null,
            ),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: owned <= 0 ? null : () => trade(OrderSide.sell),
                  child: const Text('Sell'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => trade(OrderSide.buy),
                  child: const Text('Buy'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(
            stock.name,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Text(Fmt.money(shown.close), style: context.text.displayMedium),
          ChangeText(
            change,
            prefix: _scrubbed == null
                ? '${_range.label}  '
                : '${Fmt.weekday(shown.date)}  ',
          ),
          const SizedBox(height: Gap.md),
          PriceChart(
            candles: candles,
            color: changeColor(
              context,
              candles.last.close - candles.first.close,
            ),
            asCandles: prefs.candles,
            average: prefs.showAverage
                ? average.sublist(average.length - candles.length)
                : const [],
            markers: [
              for (final o in context.watchOrders())
                if (o.symbol == stock.id && o.isFilled)
                  (date: o.closedAt!, isBuy: o.isBuy),
            ].where((m) => !m.date.isBefore(candles.first.date)).toList(),
            onScrub: (c) => setState(() => _scrubbed = c),
          ),
          const SizedBox(height: Gap.sm),
          Row(
            children: [
              Expanded(
                child: RangeSelector(
                  selected: _range,
                  onSelected: (range) => setState(() => _range = range),
                ),
              ),
              IconButton(
                tooltip: prefs.candles ? 'Line chart' : 'Candle chart',
                onPressed: () => context.read<PreferencesCubit>().set(
                  candles: !prefs.candles,
                ),
                icon: Icon(
                  prefs.candles
                      ? Icons.show_chart_rounded
                      : Icons.candlestick_chart_outlined,
                ),
              ),
            ],
          ),
          StockDetails(stock: stock),
        ],
      ),
    );
  }
}

class _WatchlistPicker extends StatelessWidget {
  const _WatchlistPicker({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$symbol in your lists', style: context.text.titleLarge),
      const SizedBox(height: Gap.sm),
      for (final list in context.watchLists())
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(list.name),
          subtitle: Text('${list.symbols.length} stocks'),
          value: list.contains(symbol),
          onChanged: (_) => context.read<CollectionCubit<Watchlist>>().update(
            list.toggled(symbol),
          ),
        ),
      const SizedBox(height: Gap.sm),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => context.pop<void>(),
          child: const Text('Done'),
        ),
      ),
    ],
  );
}
