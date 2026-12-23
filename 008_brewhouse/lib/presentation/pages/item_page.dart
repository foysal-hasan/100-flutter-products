import 'package:brewhouse/core/core.dart';

import '../../domain/drink_config.dart';
import '../../domain/menu_item.dart';
import '../actions.dart';
import '../cubits/bag_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/config_controls.dart';
import '../widgets/drink_art.dart';
import '../widgets/usual_sheet.dart';

/// Shows an item and lets the customer adjust it. With [editIndex] it changes
/// a line that is already in the bag.
class ItemPage extends StatefulWidget {
  const ItemPage({super.key, required this.item, this.initial, this.editIndex});

  final MenuItem item;
  final BagLine? initial;
  final int? editIndex;

  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  late BagLine _line =
      widget.initial ??
      BagLine(
        item: widget.item,
        config: context.read<PreferencesCubit>().state.defaultConfig,
      );

  void _set(DrinkConfig config) =>
      setState(() => _line = _line.copyWith(config: config));

  void _submit() {
    final bag = context.read<BagCubit>();
    final index = widget.editIndex;
    index == null ? bag.add(_line) : bag.edit(index, _line);
    context.pop<void>();
    if (index == null) context.toast('${widget.item.name} added to bag');
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final store = context.watchStore();
    final soldOut = item.soldOutAt.contains(store?.id);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (item.isDrink)
            IconButton(
              tooltip: 'Save as usual',
              onPressed: () => context.sheet<void>(
                (_) => UsualSheet(item: item, config: _line.config),
              ),
              icon: const Icon(Icons.bookmark_add_outlined),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          spacing: Gap.md,
          children: [
            QuantityStepper(
              value: _line.quantity,
              max: BagLine.maxQuantity,
              onChanged: (v) =>
                  setState(() => _line = _line.copyWith(quantity: v)),
            ),
            Expanded(
              child: FilledButton(
                onPressed: soldOut ? null : _submit,
                child: FittedBox(
                  child: Text(
                    soldOut
                        ? 'Sold out here'
                        : '${widget.editIndex == null ? 'Add' : 'Save'} '
                              '${usd(_line.total)}',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          SizedBox(
            height: 250,
            child: ItemArt(item, config: _line.config, radius: 28, scale: 0.86),
          ),
          const SizedBox(height: Gap.lg),
          Text(item.name, style: context.text.headlineMedium),
          const SizedBox(height: Gap.xs),
          Text(
            item.description,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.md,
            children: [
              for (final (value, label) in [
                if (item.isDrink) ('${_line.caffeine} mg', 'Caffeine'),
                ('${_line.kcal}', 'Calories'),
                (_line.isDairyFree ? 'None' : 'Contains', 'Dairy'),
              ])
                Expanded(
                  child: _Fact(value: value, label: label),
                ),
            ],
          ),
          if (item.isDrink)
            ConfigControls(item: item, config: _line.config, onChanged: _set),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        FittedBox(child: Text(value, style: context.text.titleMedium)),
        Text(
          label,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
