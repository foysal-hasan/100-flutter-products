import 'package:stockroom/core/core.dart';

import '../../domain/movement.dart';
import '../../domain/product.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/stock_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';
import '../widgets/movement_tile.dart';
import '../widgets/product_row.dart';

class LocationPage extends StatelessWidget {
  const LocationPage({super.key, required this.locationId});

  final String locationId;

  @override
  Widget build(BuildContext context) {
    final location = context.watch<CollectionCubit<Location>>().byId(
      locationId,
    );
    if (location == null) return Scaffold(appBar: AppBar());
    final products =
        context
            .watch<CollectionCubit<Product>>()
            .items
            .where((p) => p.at(locationId) > 0)
            .toList()
          ..sort((a, b) => a.bin.compareTo(b.bin));
    final movements =
        context
            .watch<CollectionCubit<Movement>>()
            .items
            .where(
              (m) => m.locationId == locationId || m.toLocationId == locationId,
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final value = products.fold<double>(
      0,
      (s, p) => s + p.at(locationId) * p.cost,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(location.name),
        actions: [
          if (context.role.canManage)
            IconButton(
              tooltip: 'Edit location',
              onPressed: () =>
                  context.sheet<void>((_) => LocationForm(location: location)),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(
                  icon: location.kind.icon,
                  label: 'Value at cost',
                  value: context.money(value, decimals: 0),
                ),
              ),
              Expanded(
                child: StatTile(
                  icon: Icons.inventory_2_outlined,
                  label: 'Items in stock',
                  value: '${products.length}',
                ),
              ),
            ],
          ),
          if (movements.isNotEmpty) ...[
            const SectionHeader('Latest movements'),
            RowGroup(
              children: [for (final m in movements.take(3)) MovementTile(m)],
            ),
          ],
          const SectionHeader('Contents'),
          if (products.isEmpty)
            const AppCard(child: Text('Nothing stored here right now.'))
          else
            RowGroup(
              children: [
                for (final p in products) ProductRow(p, locationId: locationId),
              ],
            ),
        ],
      ),
    );
  }
}

/// Manages the places that hold stock.
class LocationsPage extends StatelessWidget {
  const LocationsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Locations')),
    floatingActionButton: context.role.canManage
        ? FloatingActionButton.extended(
            heroTag: 'new_location',
            onPressed: () => context.sheet<void>((_) => const LocationForm()),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Location'),
          )
        : null,
    body: CollectionView<Location>(
      builder: (context, locations) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          RowGroup(
            children: [
              for (final l in locations)
                InfoTile(
                  leading: IconTile(l.kind.icon),
                  title: l.name,
                  subtitle: l.kind.label,
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      context.push<void>(LocationPage(locationId: l.id)),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class LocationForm extends StatefulWidget {
  const LocationForm({super.key, this.location});

  final Location? location;

  @override
  State<LocationForm> createState() => _LocationFormState();
}

class _LocationFormState extends State<LocationForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.location?.name);
  late var _kind = widget.location?.kind ?? LocationKind.warehouse;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Location>>();
    final location = Location(
      id: widget.location?.id ?? newId(),
      name: _name.text.trim(),
      kind: _kind,
    );
    final isNew = widget.location == null;
    isNew ? cubit.add(location) : cubit.update(location);
    StockDesk.of(
      context,
    ).log('Items', '${isNew ? 'Added' : 'Edited'} location ${location.name}');
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.location == null ? 'New location' : 'Edit location',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
          validator: Validators.required,
        ),
        WrapChips<LocationKind>(
          values: LocationKind.values,
          selected: _kind,
          labelOf: (k) => k.label,
          onSelected: (k) => setState(() => _kind = k),
        ),
        FilledButton(onPressed: _save, child: const Text('Save location')),
      ],
    ),
  );
}
