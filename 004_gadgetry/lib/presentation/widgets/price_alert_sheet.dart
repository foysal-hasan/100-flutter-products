import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';

/// Creates, changes or removes the price alert of one gadget.
class PriceAlertSheet extends StatefulWidget {
  const PriceAlertSheet({super.key, required this.gadget});

  final Gadget gadget;

  @override
  State<PriceAlertSheet> createState() => _PriceAlertSheetState();
}

class _PriceAlertSheetState extends State<PriceAlertSheet> {
  late final PriceAlert? _existing = context
      .read<CollectionCubit<PriceAlert>>()
      .byId(widget.gadget.id);
  late double _target = _existing?.target ?? _toFive(widget.gadget.price * 0.9);

  static double _toFive(double price) => (price / 5).round() * 5.0;

  double get _min => _toFive(widget.gadget.price * 0.5);

  Future<void> _save() async {
    final alerts = context.read<CollectionCubit<PriceAlert>>();
    final alert = PriceAlert(
      id: widget.gadget.id,
      target: _target,
      createdAt: DateTime.now(),
    );
    final isSaved = _existing == null
        ? await alerts.add(alert)
        : await alerts.update(alert);
    if (mounted && isSaved) context.pop<void>();
  }

  Future<void> _remove() async {
    final isDone = await context.read<CollectionCubit<PriceAlert>>().remove(
      widget.gadget.id,
    );
    if (mounted && isDone) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final price = widget.gadget.price;
    final target = _target.clamp(_min, price);
    final saving = 1 - target / price;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.gadget.name, style: context.text.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Now ${Fmt.money(price, decimals: 0)}. The lowest price so far was '
          '${Fmt.money(widget.gadget.lowestPrice, decimals: 0)}.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.xl),
        Text(
          'Tell me at ${Fmt.money(target, decimals: 0)}',
          style: context.text.headlineSmall,
        ),
        Text(
          '${Fmt.percent(saving)} below today',
          style: context.text.bodyMedium,
        ),
        Slider(
          value: target.toDouble(),
          min: _min,
          max: price,
          divisions: ((price - _min) / 5).round(),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
          onChanged: (value) => setState(() => _target = _toFive(value)),
        ),
        const SizedBox(height: Gap.sm),
        FilledButton(
          onPressed: _save,
          child: Text(_existing == null ? 'Set alert' : 'Change alert'),
        ),
        if (_existing != null)
          TextButton(onPressed: _remove, child: const Text('Remove alert')),
      ],
    );
  }
}
