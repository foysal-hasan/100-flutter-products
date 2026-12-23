import 'package:stockroom/core/core.dart';

import '../../domain/movement.dart';
import '../../domain/product.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/stock_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

/// Records stock in, stock out or a transfer.
class MovementFormPage extends StatefulWidget {
  const MovementFormPage({super.key, required this.type, this.productId});

  final MovementType type;
  final String? productId;

  @override
  State<MovementFormPage> createState() => _MovementFormPageState();
}

class _MovementFormPageState extends State<MovementFormPage> {
  final _form = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _reference = TextEditingController();
  late var _productId = widget.productId;
  late var _reason = widget.type.reasons.first;
  late String? _from;
  String? _to;

  @override
  void initState() {
    super.initState();
    _from = context.read<PreferencesCubit>().state.homeLocation;
  }

  @override
  void dispose() {
    _quantity.dispose();
    _reference.dispose();
    super.dispose();
  }

  Movement _movement(Product product, String actor) => Movement(
    id: newId(),
    productId: product.id,
    productName: product.name,
    type: widget.type,
    quantity: int.parse(_quantity.text.trim()),
    reason: _reason,
    date: DateTime.now(),
    locationId: _from!,
    toLocationId: _to,
    actor: actor,
    reference: _reference.text.trim(),
  );

  Future<void> _save(Product product) async {
    if (!_form.currentState!.validate()) return;
    final desk = StockDesk.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final movement = _movement(product, desk.actor);
    context.pop<void>();
    final done = await desk.record(movement);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          done
              ? '${widget.type.label} recorded: ${movement.quantity} ${product.name}'
              : 'Stock changed meanwhile. Nothing was recorded.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<CollectionCubit<Product>>().items.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final product = products.where((p) => p.id == _productId).firstOrNull;
    final locations = {
      for (final l in context.watch<CollectionCubit<Location>>().items)
        l.id: product == null
            ? l.name
            : '${l.name} (${Fmt.number(product.at(l.id))})',
    };
    final isTransfer = widget.type == MovementType.transfer;
    final isIncoming = widget.type == MovementType.stockIn;
    final available = product == null || _from == null ? 0 : product.at(_from!);
    final units = int.tryParse(_quantity.text.trim()) ?? 0;
    return FormScaffold(
      title: widget.type.label,
      formKey: _form,
      submitLabel: 'Record ${widget.type.label.toLowerCase()}',
      onSubmit: product == null ? null : () => _save(product),
      children: [
        PickerField<String>(
          label: 'Item',
          value: _productId,
          options: {for (final p in products) p.id: '${p.name} · ${p.sku}'},
          onChanged: (id) => setState(() => _productId = id),
        ),
        PickerField<String>(
          label: isTransfer ? 'From' : 'Location',
          value: _from,
          options: locations,
          onChanged: (id) => setState(() {
            _from = id;
            if (_to == id) _to = null;
          }),
        ),
        if (isTransfer)
          PickerField<String>(
            label: 'To',
            value: _to,
            options: {
              for (final MapEntry(:key, :value) in locations.entries)
                if (key != _from) key: value,
            },
            onChanged: (id) => setState(() => _to = id),
          ),
        CountField(
          controller: _quantity,
          label: 'Units',
          min: 1,
          max: isIncoming ? 100000 : available,
          maxMessage: 'Only $available available here',
          onChanged: (_) => setState(() {}),
        ),
        WrapChips<String>(
          values: widget.type.reasons,
          selected: _reason,
          labelOf: (r) => r,
          onSelected: (r) => setState(() => _reason = r),
        ),
        TextFormField(
          controller: _reference,
          decoration: const InputDecoration(
            labelText: 'Reference (optional)',
            hintText: 'Job, invoice or ticket number',
          ),
        ),
        if (product != null && units > 0 && (isIncoming || units <= available))
          Callout(
            isTransfer
                ? '${available - units} stay here. The total does not change.'
                : 'Total after this: ${Fmt.number(product.quantity + (isIncoming ? units : -units))}',
            icon: Icons.calculate_outlined,
          ),
      ],
    );
  }
}
