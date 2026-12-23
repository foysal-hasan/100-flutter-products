import 'package:packlight/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/generator.dart';
import '../../domain/trip.dart';
import '../cubits/preferences_cubit.dart';
import '../pack_context.dart';
import '../widgets/item_fields.dart';

/// Adds an item to a trip, from the closet or from scratch, or edits [item].
class ItemPage extends StatefulWidget {
  const ItemPage({super.key, required this.tripId, this.item});

  final String tripId;
  final PackItem? item;

  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  final _form = GlobalKey<FormState>();
  late ItemFieldsController _fields = _controllerFor(
    name: widget.item?.name,
    category: widget.item?.category ?? ItemCategory.clothing,
    grams: widget.item?.grams ?? 100,
    millilitres: widget.item?.millilitres ?? 0,
    restriction: widget.item?.restriction ?? Restriction.none,
  );
  late int _quantity = widget.item?.quantity ?? 1;
  late bool _isWorn = widget.item?.isWorn ?? false;
  late bool _isLastMinute = widget.item?.isLastMinute ?? false;
  late String? _bagId = widget.item?.luggageId;
  late String? _gearId = widget.item?.gearId;

  ItemFieldsController _controllerFor({
    String? name,
    required ItemCategory category,
    required int grams,
    required int millilitres,
    required Restriction restriction,
  }) => ItemFieldsController(
    name: name,
    category: category,
    grams: grams,
    millilitres: millilitres,
    restriction: restriction,
    unit: context.read<PreferencesCubit>().state.unit,
  );

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _useGear(Gear gear) {
    final previous = _fields;
    setState(() {
      _gearId = gear.id;
      _fields = _controllerFor(
        name: gear.name,
        category: gear.category,
        grams: gear.grams,
        millilitres: gear.millilitres,
        restriction: gear.restriction,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
  }

  Future<void> _save(Trip trip) async {
    if (!_form.currentState!.validate()) return;
    var item = PackItem(
      id: widget.item?.id ?? newId(),
      name: _fields.name.text.trim(),
      category: _fields.category,
      grams: _fields.grams,
      quantity: _quantity,
      isPacked: widget.item?.isPacked ?? false,
      luggageId: _bagId,
      isWorn: _isWorn,
      isLastMinute: _isLastMinute,
      millilitres: _fields.millilitres,
      restriction: _fields.restriction,
      gearId: _gearId,
      wasUsed: widget.item?.wasUsed,
    );
    if (_bagId == null) {
      item = item.copyWith(luggageId: bestBag(item, trip.luggage)?.id);
    }
    await context.updateTrip(trip.id, (t) => t.withItem(item));
    if (mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(widget.tripId);
    if (trip == null) return const Scaffold();
    final names = {for (final i in trip.items) i.name.toLowerCase()};
    final closet = context
        .watch<GearCubit>()
        .items
        .where((g) => !names.contains(g.name.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Add item' : 'Edit item'),
        actions: [
          if (widget.item != null)
            IconButton(
              tooltip: 'Remove item',
              onPressed: () {
                context
                  ..removeItem(trip.id, widget.item!)
                  ..pop<void>();
              },
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
          children: [
            if (widget.item == null && closet.isNotEmpty) ...[
              Text('From your closet', style: context.text.titleSmall),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 8,
                  children: [
                    for (final gear in closet)
                      ActionChip(
                        avatar: Icon(
                          gear.id == _gearId
                              ? Icons.check_rounded
                              : gear.category.icon,
                          size: 18,
                          color: gear.category.color,
                        ),
                        label: Text(gear.name),
                        onPressed: () => _useGear(gear),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
            ],
            ItemFields(
              key: ValueKey(_gearId),
              controller: _fields,
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text('Quantity', style: context.text.titleSmall),
                ),
                QuantityStepper(
                  value: _quantity,
                  max: 30,
                  onChanged: (v) => setState(() => _quantity = v),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Wear it on the way'),
              subtitle: const Text('Does not count towards any bag'),
              value: _isWorn,
              onChanged: (v) => setState(() => _isWorn = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Last minute'),
              subtitle: const Text('Reminds you on the day you leave'),
              value: _isLastMinute,
              onChanged: (v) => setState(() => _isLastMinute = v),
            ),
            if (!_isWorn && trip.luggage.length > 1) ...[
              const SectionHeader('Bag'),
              ChoiceChips<String?>(
                values: [null, for (final l in trip.luggage) l.id],
                selected: _bagId,
                labelOf: (id) => trip.bag(id)?.name ?? 'Best fit',
                onSelected: (id) => setState(() => _bagId = id),
              ),
            ],
            const SizedBox(height: 26),
            FilledButton(
              onPressed: () => _save(trip),
              child: Text(widget.item == null ? 'Add to list' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}
