import 'package:satoshi_view/core/core.dart';

import '../../domain/coin.dart';
import '../../domain/price_alert.dart';
import '../portfolio_context.dart';
import 'common.dart';

/// Creates an alert for [coin] on a price or a daily move.
class AlertSheet extends StatefulWidget {
  const AlertSheet({super.key, required this.coin});

  final Coin coin;

  @override
  State<AlertSheet> createState() => _AlertSheetState();
}

class _AlertSheetState extends State<AlertSheet> {
  final _target = TextEditingController();
  AlertKind _kind = AlertKind.above;
  String? _error;

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  Future<void> _save(Market market) async {
    final value = double.tryParse(_target.text.trim());
    final price = market.price(widget.coin.id);
    final usd = _kind == AlertKind.move
        ? value ?? 0
        : market.money.toUsd(value ?? 0);
    final error = value == null || value <= 0
        ? 'Enter a number above zero'
        : _kind == AlertKind.above && usd <= price
        ? 'The price is already above that'
        : _kind == AlertKind.below && usd >= price
        ? 'The price is already below that'
        : _kind == AlertKind.move && value > 90
        ? 'Use 90% or less'
        : null;
    setState(() => _error = error);
    if (error != null) return;
    final saved = await context.read<CollectionCubit<PriceAlert>>().add(
      PriceAlert(id: newId(), coinId: widget.coin.id, kind: _kind, target: usd),
    );
    if (!saved || !mounted) return;
    context
      ..toast('Alert created')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final price = market.price(widget.coin.id);
    final isMove = _kind == AlertKind.move;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CoinBadge(widget.coin, size: 36),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tell me when ${widget.coin.id}',
                    style: context.text.titleLarge,
                  ),
                  Muted('Now at ${market.money.price(price)}'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        ChoiceChips<AlertKind>(
          values: AlertKind.values,
          labelOf: (k) => k.label,
          selected: _kind,
          onSelected: (k) => setState(() {
            _kind = k;
            _error = null;
            _target.clear();
          }),
        ),
        const SizedBox(height: Gap.lg),
        TextField(
          key: const ValueKey('target'),
          controller: _target,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: context.text.headlineSmall,
          decoration: InputDecoration(
            labelText: isMove ? 'Percent' : 'Price',
            prefixText: isMove ? null : '${market.money.currency.symbol} ',
            suffixText: isMove ? '%' : null,
            errorText: _error,
          ),
        ),
        const SizedBox(height: Gap.sm),
        Wrap(
          spacing: Gap.sm,
          children: [
            for (final step
                in isMove ? const [3.0, 5.0, 10.0] : const [2.0, 5.0, 10.0])
              ActionChip(
                label: Text(
                  isMove
                      ? '${step.toInt()}%'
                      : '${_kind == AlertKind.above ? '+' : '-'}'
                            '${step.toInt()}%',
                ),
                onPressed: () {
                  final factor =
                      1 + (_kind == AlertKind.above ? step : -step) / 100;
                  _target.text = isMove
                      ? '${step.toInt()}'
                      : market.money
                            .fromUsd(price * factor)
                            .toStringAsFixed(price < 10 ? 4 : 2);
                },
              ),
          ],
        ),
        const SizedBox(height: Gap.xl),
        FilledButton(
          onPressed: () => _save(market),
          child: const Text('Create alert'),
        ),
      ],
    );
  }
}
