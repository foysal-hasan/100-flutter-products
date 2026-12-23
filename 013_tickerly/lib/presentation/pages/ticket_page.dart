import 'package:tickerly/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/market.dart';
import '../../domain/order.dart';
import '../cubits/trading_cubit.dart';
import '../market_context.dart';
import '../widgets/change_text.dart';
import '../widgets/ticket_summary.dart';
import 'order_page.dart';

/// Order ticket for market, limit and stop orders.
class TicketPage extends StatefulWidget {
  const TicketPage({super.key, required this.symbol, required this.side});

  final String symbol;
  final OrderSide side;

  @override
  State<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  final _shares = TextEditingController(text: '1');
  final _price = TextEditingController();
  final _note = TextEditingController();
  OrderType _type = OrderType.market;
  bool _dayOnly = false;
  bool _busy = false;
  String? _failure;

  @override
  void dispose() {
    _shares.dispose();
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  void _selectType(OrderType type, double current) {
    // Start on the side of the market where the order waits.
    final below = (type == OrderType.limit) == (widget.side == OrderSide.buy);
    setState(() {
      _type = type;
      _failure = null;
      _price.text = (current * (below ? 0.97 : 1.03)).toStringAsFixed(2);
    });
  }

  Future<void> _submit(Stock stock, int shares, double? trigger) async {
    if (context.readPreferences().confirmOrders) {
      final confirmed = await context.sheet<bool>(
        (_) => TicketSummary(
          stock: stock,
          side: widget.side,
          type: _type,
          shares: shares,
          triggerPrice: trigger,
          dayOnly: _dayOnly,
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _busy = true);
    final result = await context.read<TradingCubit>().place(
      stock: stock,
      side: widget.side,
      type: _type,
      shares: shares,
      triggerPrice: trigger,
      dayOnly: _dayOnly,
      note: _note.text.trim(),
    );
    if (!mounted) return;
    final order = result.order;
    if (order == null) {
      setState(() {
        _busy = false;
        _failure = result.problem;
      });
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => OrderPage(orderId: order.id, isNew: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stock = context.watchMarket()[widget.symbol];
    final portfolio = context.watchPortfolio();
    if (stock == null) return const Scaffold();
    final isBuy = widget.side == OrderSide.buy;
    final shares = int.tryParse(_shares.text) ?? 0;
    final trigger = _type == OrderType.market
        ? null
        : double.tryParse(_price.text.trim()) ?? 0;
    final price = trigger ?? stock.price;
    final problem = portfolio.check(
      side: widget.side,
      symbol: stock.id,
      shares: shares,
      price: price,
    );
    final free = portfolio.availableSharesOf(stock.id);
    final most = isBuy
        ? (price <= 0 ? 0 : portfolio.buyingPower ~/ price)
        : free;
    void setShares(int value) => setState(() {
      _failure = null;
      _shares.text = '$value';
    });
    return Scaffold(
      appBar: AppBar(title: Text('${widget.side.label} ${stock.id}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Row(
            children: [
              TickerBadge(stock.id),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stock.name, style: context.text.titleSmall),
                    Caption(
                      isBuy
                          ? '${Fmt.money(portfolio.buyingPower)} buying power'
                          : '$free shares available',
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(Fmt.money(stock.price), style: context.text.titleMedium),
                  ChangeText(stock.dayChange),
                ],
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          SegmentedButton<OrderType>(
            showSelectedIcon: false,
            segments: [
              for (final t in OrderType.values)
                ButtonSegment(value: t, label: Text(t.label)),
            ],
            selected: {_type},
            onSelectionChanged: (v) => _selectType(v.first, stock.price),
          ),
          const SizedBox(height: Gap.sm),
          Caption(_type.help, maxLines: 2),
          const SizedBox(height: Gap.lg),
          TextField(
            key: const ValueKey('shares'),
            controller: _shares,
            keyboardType: TextInputType.number,
            style: context.text.headlineSmall,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            onChanged: (_) => setState(() => _failure = null),
            decoration: InputDecoration(
              labelText: 'Shares',
              errorText: _failure ?? (_shares.text.isEmpty ? null : problem),
            ),
          ),
          const SizedBox(height: Gap.sm),
          Wrap(
            spacing: Gap.sm,
            children: [
              for (final (label, value) in [
                ('10', 10),
                ('25%', most ~/ 4),
                ('Half', most ~/ 2),
                (isBuy ? 'Max $most' : 'All $most', most),
              ])
                if (value > 0)
                  ActionChip(
                    label: Text(label),
                    onPressed: () => setShares(value),
                  ),
            ],
          ),
          if (_type != OrderType.market) ...[
            const SizedBox(height: Gap.md),
            TextField(
              key: const ValueKey('trigger'),
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() => _failure = null),
              decoration: InputDecoration(
                labelText: '${_type.label} price',
                prefixText: r'$ ',
                helperText: price > 0
                    ? '${signedPercent(price / stock.price - 1)} from the '
                          'current price'
                    : null,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Only today'),
              subtitle: const Text('Otherwise it stays open until you cancel.'),
              value: _dayOnly,
              onChanged: (v) => setState(() => _dayOnly = v),
            ),
          ],
          const SizedBox(height: Gap.md),
          TextField(
            controller: _note,
            maxLength: 120,
            decoration: const InputDecoration(
              labelText: 'Why this trade? (optional)',
            ),
          ),
          DataRowTile(
            isBuy ? 'Estimated cost' : 'Estimated proceeds',
            Fmt.money(shares * price),
          ),
          DataRowTile(
            isBuy ? 'Buying power after' : 'Shares left',
            isBuy
                ? Fmt.money(portfolio.buyingPower - shares * price)
                : '${portfolio.sharesOf(stock.id) - shares}',
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(
            onPressed: _busy || problem != null
                ? null
                : () => _submit(stock, shares, trigger),
            child: Text(
              _type == OrderType.market
                  ? '${widget.side.label} $shares ${shares == 1 ? 'share' : 'shares'}'
                  : 'Place ${_type.label.toLowerCase()} order',
            ),
          ),
        ],
      ),
    );
  }
}
