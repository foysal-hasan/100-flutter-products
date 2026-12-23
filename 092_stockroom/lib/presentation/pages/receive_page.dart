import 'package:stockroom/core/core.dart';

import '../../domain/purchase_order.dart';
import '../cubits/stock_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

/// Books a full or partial delivery.
class ReceivePage extends StatefulWidget {
  const ReceivePage({super.key, required this.order});

  final PurchaseOrder order;

  @override
  State<ReceivePage> createState() => _ReceivePageState();
}

class _ReceivePageState extends State<ReceivePage> {
  final _form = GlobalKey<FormState>();
  late final _open = widget.order.lines
      .where((l) => l.outstanding > 0)
      .toList();
  late final _fields = {
    for (final l in _open)
      l.productId: TextEditingController(text: '${l.outstanding}'),
  };

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  Map<String, int> get _units => {
    for (final MapEntry(:key, :value) in _fields.entries)
      key: int.tryParse(value.text.trim()) ?? 0,
  };

  int get _total => _units.values.fold(0, (sum, n) => sum + n);

  void _fill(bool all) => setState(() {
    for (final l in _open) {
      _fields[l.productId]!.text = all ? '${l.outstanding}' : '0';
    }
  });

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final total = _total;
    final desk = StockDesk.of(context);
    context
      ..pop<void>()
      ..toast('$total units added to stock');
    await desk.receive(widget.order, _units);
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: 'Receive ${widget.order.number}',
    formKey: _form,
    submitLabel: 'Add $_total units to stock',
    onSubmit: _total == 0 ? null : _save,
    actions: [
      TextButton(
        onPressed: () => _fill(_total == 0),
        child: Text(_total == 0 ? 'Fill all' : 'Set to zero'),
      ),
    ],
    children: [
      const Muted(
        'Enter what arrived. Anything missing stays open on the order.',
      ),
      for (final line in _open)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.name, style: context.text.titleSmall),
                    Muted('${line.outstanding} outstanding'),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 112,
              child: CountField(
                controller: _fields[line.productId]!,
                label: 'Arrived',
                max: line.outstanding,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
    ],
  );
}
