import 'package:satoshi_view/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/coin.dart';
import '../../domain/currency.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';

/// Converts one amount into every currency and favourite coin at once.
class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final _amount = TextEditingController(text: '1');
  String _from = 'BTC';
  String _to = 'USD';

  static final _fiat = {
    for (final c in DisplayCurrency.values)
      if (c.usdRate != null) c.code: c,
  };

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pick(Market market, {required bool isFrom}) async {
    final symbol = await pickOption<String>(
      context,
      title: isFrom ? 'You have' : 'You get',
      values: [..._fiat.keys, for (final c in market.coins) c.id],
      selected: isFrom ? _from : _to,
      labelOf: (s) => market.coin(s)?.name ?? s,
      leadingOf: (s) => _AssetBadge(s, coin: market.coin(s)),
    );
    if (symbol == null || !mounted) return;
    setState(() {
      // Choosing the other side swaps the two.
      if (isFrom) {
        if (symbol == _to) _to = _from;
        _from = symbol;
      } else {
        if (symbol == _from) _from = _to;
        _to = symbol;
      }
    });
  }

  void _swap(double result) => setState(() {
    final previous = _from;
    _from = _to;
    _to = previous;
    if (result > 0) _amount.text = formatAmount(result);
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Convert')),
    body: CollectionView<Coin>(
      builder: (context, _) {
        final market = context.watchMarket();
        double rate(String s) => _fiat[s]?.usdRate ?? market.price(s);
        final amount = double.tryParse(_amount.text.replaceAll(',', ''));
        final isValid = amount != null && amount > 0 && amount <= 1e12;
        double into(String symbol) => convert(
          isValid ? amount : 0,
          fromPrice: rate(_from),
          toPrice: rate(symbol),
        );
        final result = into(_to);
        final more = [
          ..._fiat.keys,
          ...context.watchPreferences().favourites,
        ].where((s) => s != _from && s != _to);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            AppCard(
              padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Muted('You have'),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('amount'),
                          controller: _amount,
                          style: context.text.headlineMedium,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorText: isValid ? null : 'Enter an amount',
                          ),
                        ),
                      ),
                      _AssetButton(
                        _from,
                        coin: market.coin(_from),
                        onTap: () => _pick(market, isFrom: true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: IconButton.filled(
                  tooltip: 'Swap',
                  onPressed: () => _swap(result),
                  icon: const Icon(Icons.swap_vert_rounded),
                ),
              ),
            ),
            AppCard(
              color: context.colors.primary.withValues(alpha: 0.14),
              padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Muted('You get'),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _display(_to, result),
                            style: context.text.headlineMedium,
                          ),
                        ),
                      ),
                      const SizedBox(width: Gap.sm),
                      _AssetButton(
                        _to,
                        coin: market.coin(_to),
                        onTap: () => _pick(market, isFrom: false),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.md),
            Muted(
              '1 $_from = '
              '${_display(_to, convert(1, fromPrice: rate(_from), toPrice: rate(_to)))} '
              '$_to',
              align: TextAlign.center,
            ),
            const SizedBox(height: Gap.md),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Gap.sm,
              children: [
                for (final v in const ['0.01', '0.1', '1', '10', '100', '1000'])
                  ActionChip(
                    label: Text(v),
                    onPressed: () => setState(() => _amount.text = v),
                  ),
              ],
            ),
            const SectionHeader('The same amount in'),
            for (final s in more)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: _AssetBadge(s, coin: market.coin(s)),
                title: Text(market.coin(s)?.name ?? s),
                trailing: Text(
                  _display(s, into(s)),
                  style: context.text.titleSmall,
                ),
                onTap: () => setState(() => _to = s),
              ),
          ],
        );
      },
    ),
  );

  static String _display(String symbol, double value) =>
      _fiat.containsKey(symbol) && value >= 0.01
      ? Fmt.number(value, decimals: 2)
      : formatAmount(value);
}

class _AssetBadge extends StatelessWidget {
  const _AssetBadge(this.symbol, {required this.coin});

  final String symbol;
  final Coin? coin;

  @override
  Widget build(BuildContext context) => coin != null
      ? CoinBadge(coin, size: 36)
      : CircleAvatar(
          radius: 18,
          backgroundColor: context.colors.onSurface.withValues(alpha: 0.08),
          child: Text(
            _ConverterPageState._fiat[symbol]?.symbol ?? symbol,
            style: context.text.titleMedium,
          ),
        );
}

class _AssetButton extends StatelessWidget {
  const _AssetButton(this.symbol, {required this.coin, required this.onTap});

  final String symbol;
  final Coin? coin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    borderRadius: BorderRadius.circular(99),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 10, 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            _AssetBadge(symbol, coin: coin),
            Text(symbol, style: context.text.titleSmall),
            const Icon(Icons.expand_more_rounded, size: 18),
          ],
        ),
      ),
    ),
  );
}
