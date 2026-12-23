import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/food_order.dart';
import '../formatting.dart';

/// Reports a problem with a delivered order and refunds affected items.
class HelpPage extends StatefulWidget {
  const HelpPage({super.key, required this.order});

  final FoodOrder order;

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  static const _issues = [
    ('Missing item', Icons.remove_shopping_cart_outlined),
    ('Wrong item', Icons.swap_horiz_rounded),
    ('Arrived cold', Icons.ac_unit_rounded),
    ('Damaged', Icons.broken_image_outlined),
  ];

  String? _issue;
  final Set<int> _affected = {};

  int get _refund =>
      widget.order.refundFor(_affected.map((i) => widget.order.items[i]));

  Future<void> _submit() async {
    final orders = context.read<CollectionCubit<FoodOrder>>();
    if (!widget.order.canReportAt(Clock.now())) {
      context.toast('The 7 day window for this order has closed');
      return;
    }
    final amount = _refund;
    context
      ..pop<void>()
      ..toast('${usd(amount)} is on its way to ${widget.order.payment}');
    await orders.update(widget.order.copyWith(issue: _issue, refunded: amount));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Get help')),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: FilledButton(
        onPressed: _issue == null || _affected.isEmpty ? null : _submit,
        child: Text(
          _affected.isEmpty
              ? 'Choose affected items'
              : 'Request ${usd(_refund)} refund',
        ),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Text('What happened?', style: context.text.headlineSmall),
        const SizedBox(height: Gap.lg),
        GridView.extent(
          maxCrossAxisExtent: 220,
          mainAxisSpacing: Gap.md,
          crossAxisSpacing: Gap.md,
          childAspectRatio: 1.7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final (label, icon) in _issues)
              Card(
                color: _issue == label
                    ? context.colors.primary.withValues(alpha: 0.12)
                    : null,
                child: InkWell(
                  onTap: () => setState(() => _issue = label),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 6,
                    children: [
                      Icon(icon, color: context.colors.primary),
                      Text(label, style: context.text.titleSmall),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SectionHeader('Which items?'),
        Card(
          child: Column(
            children: [
              for (final (i, item) in widget.order.items.indexed)
                CheckboxListTile(
                  title: Text('${item.quantity}x ${item.name}'),
                  subtitle: Text(usd(item.total)),
                  value: _affected.contains(i),
                  onChanged: (on) => setState(
                    () => on! ? _affected.add(i) : _affected.remove(i),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: Gap.md),
        Text(
          widget.order.discount > 0
              ? 'Refunds take off the share of the discount you used.'
              : 'Refunds go back to the original payment method.',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
