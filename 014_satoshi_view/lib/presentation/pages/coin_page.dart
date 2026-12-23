import 'package:satoshi_view/core/core.dart';

import '../../domain/coin.dart';
import '../../domain/transaction.dart';
import '../cubits/preferences_cubit.dart';
import '../portfolio_context.dart';
import '../widgets/alert_sheet.dart';
import '../widgets/common.dart';
import '../widgets/portfolio_sections.dart';
import '../widgets/position_details.dart';
import '../widgets/tx_tile.dart';
import 'activity_page.dart';
import 'tx_form_page.dart';

class CoinPage extends StatefulWidget {
  const CoinPage({super.key, required this.coinId});

  final String coinId;

  @override
  State<CoinPage> createState() => _CoinPageState();
}

class _CoinPageState extends State<CoinPage> {
  ChartRange _range = ChartRange.month;

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final coin = market.coin(widget.coinId);
    if (coin == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Coin not found',
        ),
      );
    }
    final price = market.price(coin.id);
    final values = coin.range(_range, live: price);
    final sorted = [...values]..sort();
    final change = coin.changeOver(_range, price);
    final position = context.watchLedger().position(coin.id);
    final isFavourite = context.watchPreferences().favourites.contains(coin.id);
    final history =
        context.watchTransactions().where((t) => t.coinId == coin.id).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    void record(TxType type) =>
        context.push<void>(TxFormPage(coinId: coin.id, type: type));
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CoinBadge(coin, size: 30),
            const SizedBox(width: Gap.sm),
            Flexible(child: Text(coin.name)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Create price alert',
            onPressed: () => context.sheet<void>((_) => AlertSheet(coin: coin)),
            icon: const Icon(Icons.add_alert_outlined),
          ),
          IconButton(
            tooltip: isFavourite ? 'Remove favourite' : 'Make favourite',
            onPressed: () =>
                context.read<PreferencesCubit>().toggleFavourite(coin.id),
            icon: Icon(
              isFavourite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: isFavourite ? context.colors.primary : null,
            ),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: position == null
                      ? null
                      : () => record(TxType.sell),
                  child: const Text('Add sale'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => record(TxType.buy),
                  child: const Text('Add purchase'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(market.money.price(price), style: context.text.displaySmall),
          Text(
            '${signedPercent(change)} in ${_range.label}',
            style: context.text.labelLarge?.copyWith(
              color: trendColor(context, change),
            ),
          ),
          const SizedBox(height: Gap.lg),
          LineChart(values: values, height: 200, color: Color(coin.color)),
          const SizedBox(height: Gap.md),
          RangeBar(
            selected: _range,
            onSelected: (r) => setState(() => _range = r),
          ),
          if (position != null) ...[
            const SectionHeader('Your position'),
            PositionDetails(position: position, market: market),
          ],
          const SectionHeader('Market'),
          InfoCard(
            rows: [
              InfoRow('Today', signedPercent(coin.dayChange(price))),
              InfoRow('${_range.label} low', market.money.price(sorted.first)),
              InfoRow('${_range.label} high', market.money.price(sorted.last)),
              InfoRow('Market value', '\$${Fmt.compact(coin.supply * price)}'),
              InfoRow(
                'In circulation',
                coin.maxSupply == null
                    ? '${Fmt.compact(coin.supply)}, no cap'
                    : '${Fmt.compact(coin.supply)} of '
                          '${Fmt.compact(coin.maxSupply!)}',
              ),
              InfoRow('Category', coin.category),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Text(coin.about, style: context.text.bodyMedium),
          if (history.isNotEmpty) ...[
            SectionHeader(
              'History',
              actionLabel: 'All ${history.length}',
              onAction: () => context.push<void>(ActivityPage(coinId: coin.id)),
            ),
            for (final t in history.take(4)) TxTile(t),
          ],
        ],
      ),
    );
  }
}
