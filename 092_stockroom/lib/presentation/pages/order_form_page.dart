import 'package:stockroom/core/core.dart';

import '../../domain/product.dart';
import '../../domain/purchase_order.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/stock_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

/// Creates a draft order or edits one.
class OrderFormPage extends StatefulWidget {
  const OrderFormPage({
    super.key,
    this.order,
    this.supplierId,
    this.lines = const [],
  });

  final PurchaseOrder? order;
  final String? supplierId;

  /// Prefilled lines of a new order.
  final List<OrderLine> lines;

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  final _form = GlobalKey<FormState>();
  late var _supplierId = widget.order?.supplierId ?? widget.supplierId;
  late var _lines = [...?widget.order?.lines, ...widget.lines];
  late String? _locationId;
  DateTime? _expected;

  @override
  void initState() {
    super.initState();
    _expected = widget.order?.expected;
    _locationId =
        widget.order?.locationId ??
        context.read<PreferencesCubit>().state.homeLocation;
  }

  DateTime _date(Supplier? supplier) {
    final now = DateTime.now();
    return _expected ??
        DateTime(now.year, now.month, now.day + (supplier?.leadDays ?? 7), 12);
  }

  Future<void> _addLine() async {
    final product = await context.sheet<Product>(
      (_) => _ProductPicker(
        supplierId: _supplierId!,
        chosen: {for (final l in _lines) l.productId},
      ),
    );
    if (product == null || !mounted) return;
    setState(
      () => _lines = [
        ..._lines,
        OrderLine(
          productId: product.id,
          name: product.name,
          ordered: product.packSize,
          unitCost: product.cost,
        ),
      ],
    );
  }

  void _setUnits(OrderLine line, int units) => setState(
    () => _lines = [
      for (final l in _lines)
        l.productId == line.productId ? l.copyWith(ordered: units) : l,
    ],
  );

  void _save(Supplier supplier) {
    if (!_form.currentState!.validate()) return;
    final orders = context.read<CollectionCubit<PurchaseOrder>>().items;
    StockDesk.of(context).saveOrder(
      PurchaseOrder(
        id: widget.order?.id ?? newId(),
        number:
            widget.order?.number ??
            nextNumber(orders.map((o) => o.number), 'PO'),
        supplierId: supplier.id,
        locationId: _locationId!,
        lines: _lines,
        createdAt: widget.order?.createdAt ?? DateTime.now(),
        expected: _date(supplier),
      ),
      supplier.name,
    );
    context
      ..pop<void>()
      ..toast('Draft saved');
  }

  @override
  Widget build(BuildContext context) {
    final suppliers = context.watch<CollectionCubit<Supplier>>();
    final supplier = suppliers.byId(_supplierId ?? '');
    final total = _lines.fold<double>(0, (sum, l) => sum + l.total);
    return FormScaffold(
      title: widget.order?.number ?? 'New order',
      formKey: _form,
      submitLabel: 'Save draft · ${context.money(total)}',
      onSubmit: supplier == null || _lines.isEmpty
          ? null
          : () => _save(supplier),
      children: [
        PickerField<String>(
          label: 'Supplier',
          value: _supplierId,
          options: {for (final s in suppliers.items) s.id: s.name},
          onChanged: (id) => setState(() {
            if (id != _supplierId) _lines = [];
            _supplierId = id;
          }),
        ),
        PickerField<String>(
          label: 'Deliver to',
          value: _locationId,
          options: {
            for (final l in context.watch<CollectionCubit<Location>>().items)
              l.id: l.name,
          },
          onChanged: (id) => setState(() => _locationId = id),
        ),
        DateField(
          label: 'Expected delivery',
          value: _date(supplier),
          onChanged: (d) => setState(() => _expected = d),
        ),
        SectionHeader(
          'Items',
          actionLabel: supplier == null ? null : 'Add item',
          onAction: _addLine,
          padding: EdgeInsets.zero,
        ),
        if (_lines.isEmpty)
          AppCard(
            onTap: supplier == null ? null : _addLine,
            child: Muted(
              supplier == null
                  ? 'Choose a supplier first.'
                  : 'Add the first item from ${supplier.name}.',
            ),
          )
        else
          RowGroup(
            children: [
              for (final line in _lines)
                _LineEditor(
                  line,
                  onUnits: (units) => _setUnits(line, units),
                  onRemove: () => setState(
                    () => _lines = _lines.where((l) => l != line).toList(),
                  ),
                ),
            ],
          ),
        if (supplier != null &&
            _lines.isNotEmpty &&
            total < supplier.minimumOrder)
          Callout(
            '${supplier.name} asks for at least ${context.money(supplier.minimumOrder)}.',
            icon: Icons.info_outline_rounded,
            color: context.colors.tertiary,
          ),
      ],
    );
  }
}

class _LineEditor extends StatelessWidget {
  const _LineEditor(this.line, {required this.onUnits, required this.onRemove});

  final OrderLine line;
  final ValueChanged<int> onUnits;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                line.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
              Muted(
                '${context.money(line.unitCost)} each · ${context.money(line.total)}',
                maxLines: 1,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Remove ${line.name}',
          onPressed: onRemove,
          icon: const Icon(Icons.close_rounded, size: 20),
        ),
        SizedBox(
          width: 76,
          child: TextFormField(
            key: ValueKey(line.productId),
            initialValue: '${line.ordered}',
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(vertical: 10),
              isDense: true,
            ),
            validator: (text) {
              final units = int.tryParse(text ?? '') ?? 0;
              return units < 1 || units > 100000 ? 'Invalid' : null;
            },
            onChanged: (text) {
              final units = int.tryParse(text) ?? 0;
              if (units > 0 && units <= 100000) onUnits(units);
            },
          ),
        ),
      ],
    ),
  );
}

class _ProductPicker extends StatelessWidget {
  const _ProductPicker({required this.supplierId, required this.chosen});

  final String supplierId;
  final Set<String> chosen;

  @override
  Widget build(BuildContext context) {
    final products =
        context
            .watch<CollectionCubit<Product>>()
            .items
            .where((p) => p.supplierId == supplierId && !chosen.contains(p.id))
            .toList()
          ..sort((a, b) => a.fill.compareTo(b.fill));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Add item', style: context.text.titleLarge),
        const SizedBox(height: 12),
        if (products.isEmpty)
          const Muted('Every item of this supplier is on the order.')
        else
          RowGroup(
            children: [
              for (final p in products)
                InfoTile(
                  title: p.name,
                  subtitle:
                      '${Fmt.number(p.quantity)} on hand · packs of ${p.packSize}',
                  subtitleColor: p.isLow ? context.colors.tertiary : null,
                  trailing: Text(
                    context.money(p.cost),
                    style: context.text.titleSmall,
                  ),
                  onTap: () => context.pop(p),
                ),
            ],
          ),
      ],
    );
  }
}
