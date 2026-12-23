import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import '../../domain/watchlist.dart';
import '../market_context.dart';
import '../widgets/change_text.dart';

/// Creates a price alert for [stock] and lists the active ones.
class AlertSheet extends StatefulWidget {
  const AlertSheet(this.stock, {super.key});

  final Stock stock;

  @override
  State<AlertSheet> createState() => _AlertSheetState();
}

class _AlertSheetState extends State<AlertSheet> {
  late final _price = TextEditingController(
    text: (widget.stock.price * 1.05).toStringAsFixed(2),
  );
  String? _error;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Future<void> _create(double current) async {
    final target = double.tryParse(_price.text.trim());
    final error = Validators.number(min: 0.01, max: 100000)(_price.text);
    if (error != null || target == null) {
      setState(() => _error = error);
      return;
    }
    if (target == current) {
      setState(() => _error = 'The price is already there');
      return;
    }
    final cubit = context.read<CollectionCubit<PriceAlert>>();
    final saved = await cubit.add(
      PriceAlert.create(
        symbol: widget.stock.id,
        target: target,
        current: current,
        now: DateTime.now(),
      ),
    );
    if (!saved || !mounted) return;
    context
      ..toast(
        'We tell you when ${widget.stock.id} reaches '
        '${Fmt.money(target)}',
      )
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final current =
        context.watchMarket()[widget.stock.id]?.price ?? widget.stock.price;
    final target = double.tryParse(_price.text.trim());
    final active = context
        .watchAlerts()
        .where((a) => a.symbol == widget.stock.id && a.isActive)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Alert for ${widget.stock.id}', style: context.text.titleLarge),
        Caption('Now at ${Fmt.money(current)}'),
        const SizedBox(height: Gap.lg),
        TextField(
          key: const ValueKey('alert'),
          controller: _price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: context.text.headlineSmall,
          onChanged: (_) => setState(() => _error = null),
          decoration: InputDecoration(
            labelText: 'Target price',
            prefixText: r'$ ',
            errorText: _error,
            helperText: target == null || target == current
                ? null
                : '${signedPercent(target / current - 1)} from now',
          ),
        ),
        const SizedBox(height: Gap.sm),
        Wrap(
          spacing: Gap.sm,
          children: [
            for (final step in const [-0.1, -0.05, 0.05, 0.1])
              ActionChip(
                label: Text('${step > 0 ? '+' : ''}${Fmt.percent(step)}'),
                onPressed: () => setState(
                  () => _price.text = (current * (1 + step)).toStringAsFixed(2),
                ),
              ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(
          onPressed: () => _create(current),
          child: const Text('Create alert'),
        ),
        if (active.isNotEmpty) const SectionHeader('Active'),
        for (final a in active) AlertTile(a, showSymbol: false),
      ],
    );
  }
}

class AlertTile extends StatelessWidget {
  const AlertTile(this.alert, {super.key, this.showSymbol = true, this.onTap});

  final PriceAlert alert;
  final bool showSymbol;
  final VoidCallback? onTap;

  Future<void> _delete(BuildContext context) async {
    final cubit = context.read<CollectionCubit<PriceAlert>>();
    if (!await cubit.remove(alert.id) || !context.mounted) return;
    context.undoable('Alert deleted', () => cubit.add(alert));
  }

  @override
  Widget build(BuildContext context) {
    final price = context.watchMarket()[alert.symbol]?.price;
    final direction = alert.isAbove ? 'Rises to' : 'Falls to';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: showSymbol
          ? TickerBadge(alert.symbol)
          : Icon(
              alert.isAbove
                  ? Icons.north_east_rounded
                  : Icons.south_east_rounded,
              color: changeColor(context, alert.isAbove ? 1 : -1),
            ),
      title: Text(
        '${showSymbol ? '${alert.symbol} ' : ''}'
        '${showSymbol ? direction.toLowerCase() : direction} '
        '${Fmt.money(alert.price)}',
      ),
      subtitle: Text(
        alert.isActive
            ? price == null
                  ? 'Waiting'
                  : '${Fmt.percent((alert.price / price - 1).abs(), decimals: 1)} away'
            : 'Reached ${Fmt.ago(alert.triggeredAt!)}',
      ),
      trailing: IconButton(
        tooltip: 'Delete alert',
        onPressed: () => _delete(context),
        icon: const Icon(Icons.close_rounded, size: 20),
      ),
    );
  }
}
