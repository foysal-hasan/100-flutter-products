import 'package:posly/core/core.dart';

import '../../domain/sale.dart';
import '../../domain/shift.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/shop_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

/// Returns whole or partial sales. The amount follows from the units.
class RefundPage extends StatefulWidget {
  const RefundPage({super.key, required this.sale});

  final Sale sale;

  @override
  State<RefundPage> createState() => _RefundPageState();
}

class _RefundPageState extends State<RefundPage> {
  static const _reasons = [
    'Wrong order',
    'Quality complaint',
    'Changed mind',
    'Charged twice',
  ];

  final _units = <String, int>{};
  late var _method =
      widget.sale.payments.firstOrNull?.method ?? PaymentMethod.cash;
  var _reason = _reasons.first;
  var _restock = false;

  void _all() => setState(() {
    for (final l in widget.sale.ticket.lines) {
      _units[l.key] = widget.sale.refundableUnits(l);
    }
  });

  Future<void> _save(int cents) async {
    final desk = ShopDesk.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await context.confirm(
      title: 'Refund ${desk.format(cents)}?',
      message: 'Return the money by ${_method.label.toLowerCase()}.',
      action: 'Refund',
    );
    if (!confirmed) return;
    await desk.refund(
      widget.sale,
      units: {
        for (final MapEntry(:key, :value) in _units.entries)
          if (value > 0) key: value,
      },
      method: _method,
      reason: _reason,
      restock: _restock,
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final cents = widget.sale.refundAmount(_units);
    final shift = context.openShift;
    final needsDrawer = _method == PaymentMethod.cash;
    final inDrawer = shift == null
        ? 0
        : DrawerSummary(
            shift,
            context.watch<CollectionCubit<Sale>>().items,
          ).expectedCents;
    final problem = !needsDrawer
        ? null
        : shift == null
        ? 'Open the cash drawer to refund cash.'
        : cents > inDrawer
        ? 'There is not enough cash in the drawer.'
        : null;
    return Scaffold(
      appBar: AppBar(
        title: Text('Refund ${widget.sale.number}'),
        actions: [TextButton(onPressed: _all, child: const Text('Select all'))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          RowGroup(
            children: [
              for (final line in widget.sale.ticket.lines)
                InfoTile(
                  title: line.name,
                  subtitle: [
                    if (line.details.isNotEmpty) line.details,
                    '${widget.sale.refundableUnits(line)} of ${line.quantity} can be refunded',
                  ].join('\n'),
                  trailing: QuantityStepper(
                    min: 0,
                    max: widget.sale.refundableUnits(line),
                    value: _units[line.key] ?? 0,
                    onChanged: (q) => setState(() => _units[line.key] = q),
                  ),
                ),
            ],
          ),
          const SectionHeader('Reason'),
          WrapChips<String>(
            values: _reasons,
            selected: _reason,
            labelOf: (r) => r,
            onSelected: (r) => setState(() => _reason = r),
          ),
          const SectionHeader('Pay back by'),
          WrapChips<PaymentMethod>(
            values: PaymentMethod.values,
            selected: _method,
            labelOf: (m) => m.label,
            onSelected: (m) => setState(() => _method = m),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Put items back in stock'),
            value: _restock,
            onChanged: (v) => setState(() => _restock = v),
          ),
          if (problem != null)
            Callout(
              problem,
              icon: Icons.error_outline_rounded,
              color: context.colors.error,
            )
          else
            const Muted(
              'Includes the share of discount and tax. Tips are not refunded.',
            ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        child: FilledButton(
          onPressed: cents == 0 || problem != null ? null : () => _save(cents),
          child: Text(
            cents == 0
                ? 'Choose what comes back'
                : 'Refund ${context.money(cents)}',
          ),
        ),
      ),
    );
  }
}
