import 'package:posly/core/core.dart';

import '../../domain/item.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/ticket_cubit.dart';

/// Chooses options, quantity and a note before adding an item.
class OptionsSheet extends StatefulWidget {
  const OptionsSheet(this.item, {super.key});

  final Item item;

  @override
  State<OptionsSheet> createState() => _OptionsSheetState();
}

class _OptionsSheetState extends State<OptionsSheet> {
  final _note = TextEditingController();
  late final List<OptionGroup> _groups;
  final _chosen = <String, Set<ItemOption>>{};
  var _quantity = 1;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<CollectionCubit<OptionGroup>>();
    _groups = [
      for (final id in widget.item.groupIds)
        if (cubit.byId(id) case final group? when group.options.isNotEmpty)
          group,
    ];
    for (final group in _groups) {
      _chosen[group.id] = {if (group.isSingle) group.options.first};
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  List<ItemOption> get _options => [
    for (final group in _groups)
      for (final option in group.options)
        if (_chosen[group.id]!.contains(option)) option,
  ];

  void _toggle(OptionGroup group, ItemOption option) => setState(() {
    final set = _chosen[group.id]!;
    if (group.isSingle) {
      _chosen[group.id] = {option};
    } else if (!set.remove(option)) {
      set.add(option);
    }
  });

  void _add() {
    final added = context.read<TicketCubit>().add(
      widget.item,
      options: _options,
      quantity: _quantity,
      note: _note.text,
    );
    if (!added) context.toast('Only ${widget.item.stock} left');
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final unit =
        item.priceCents + _options.fold<int>(0, (sum, o) => sum + o.priceCents);
    final taken = context.watch<TicketCubit>().state.unitsOf(item.id);
    final max = item.stock == null ? 99 : (item.stock! - taken).clamp(1, 99);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(item.name, style: context.text.titleLarge),
        for (final group in _groups) ...[
          SectionHeader(
            group.name,
            padding: const EdgeInsets.only(top: 18, bottom: 8),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final option in group.options)
                FilterChip(
                  label: Text(
                    option.priceCents == 0
                        ? option.name
                        : '${option.name}  +${context.money(option.priceCents)}',
                    style: TextStyle(
                      color: _chosen[group.id]!.contains(option)
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: _chosen[group.id]!.contains(option),
                  onSelected: (_) => _toggle(group, option),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Note for the kitchen'),
        ),
        const SizedBox(height: 16),
        Row(
          spacing: 14,
          children: [
            QuantityStepper(
              value: _quantity,
              max: max,
              onChanged: (q) => setState(() => _quantity = q),
            ),
            Expanded(
              child: FilledButton(
                onPressed: _add,
                child: Text('Add  ${context.money(unit * _quantity)}'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
