import 'package:solemate/core/core.dart';

import '../../domain/order.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/product_thumb.dart';

/// Books a return for some or all items of a delivered order.
class ReturnPage extends StatefulWidget {
  const ReturnPage({super.key, required this.order});

  final Order order;

  @override
  State<ReturnPage> createState() => _ReturnPageState();
}

class _ReturnPageState extends State<ReturnPage> {
  late final Set<String> _lineIds = {
    if (widget.order.lines.length == 1) widget.order.lines.first.id,
  };
  ReturnReason? _reason;

  Future<void> _submit(ReturnReason reason) async {
    final now = DateTime.now();
    if (!widget.order.canReturn(now)) {
      context.toast('The return window has closed');
      return;
    }
    final isSaved = await context.read<CollectionCubit<Order>>().update(
      widget.order.withReturn(
        ReturnRequest(
          lineIds: _lineIds.toList(),
          reason: reason,
          requestedAt: now,
          refund: widget.order.refundFor(_lineIds),
        ),
      ),
    );
    if (!mounted || !isSaved) return;
    context
      ..pop<void>()
      ..toast('Return booked');
  }

  @override
  Widget build(BuildContext context) {
    final refund = widget.order.refundFor(_lineIds);
    final reason = _reason;
    return Scaffold(
      appBar: AppBar(title: const Text('Return items')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            'Until ${Fmt.date(widget.order.returnBefore)}, unworn and in the '
            'original box.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('What are you sending back?'),
          for (final line in widget.order.lines)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _lineIds.contains(line.id),
              onChanged: (isOn) => setState(
                () => isOn ?? false
                    ? _lineIds.add(line.id)
                    : _lineIds.remove(line.id),
              ),
              secondary: ProductThumb(productId: line.productId, size: 56),
              title: Text(line.name, style: context.text.titleSmall),
              subtitle: Text(context.sizes.format(line.size)),
            ),
          const SectionHeader('Why?'),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final option in ReturnReason.values)
                ChoiceChip(
                  label: Text(
                    option.label,
                    style: TextStyle(
                      color: option == reason
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: option == reason,
                  onSelected: (_) => setState(() => _reason = option),
                ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Text('Your refund', style: context.text.titleMedium),
                ),
                Text(Fmt.money(refund), style: context.text.titleLarge),
              ],
            ),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'Discounts are shared across the items. Delivery is refunded when '
            'everything comes back.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _lineIds.isEmpty || reason == null
              ? null
              : () => _submit(reason),
          child: Text(
            _lineIds.isEmpty
                ? 'Select an item'
                : reason == null
                ? 'Choose a reason'
                : 'Book return',
          ),
        ),
      ),
    );
  }
}
