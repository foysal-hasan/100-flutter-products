import 'package:meetcircle/core/core.dart';

import '../../domain/venues.dart';
import '../../domain/place.dart';
import 'lookups.dart';

/// Picks a known venue or describes another place.
Future<Place?> pickPlace(BuildContext context) =>
    context.sheet<Place>((_) => const _PlacePicker());

class _PlacePicker extends StatefulWidget {
  const _PlacePicker();

  @override
  State<_PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<_PlacePicker> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  var _area = Area.oldTown;
  bool _isCustom = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  void _useCustom() {
    if (!_form.currentState!.validate()) return;
    context.pop(
      Place(
        name: _name.text.trim(),
        address: _address.text.trim(),
        x: _area.x,
        y: _area.y,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _isCustom
      ? Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Text('Somewhere else', style: context.text.titleLarge),
              TextFormField(
                controller: _name,
                validator: Validators.required,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextFormField(
                controller: _address,
                validator: Validators.required,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              DropdownButtonFormField<Area>(
                initialValue: _area,
                decoration: const InputDecoration(labelText: 'Neighbourhood'),
                items: [
                  for (final area in Area.values)
                    DropdownMenuItem(value: area, child: Text(area.label)),
                ],
                onChanged: (v) => _area = v!,
              ),
              FilledButton(
                onPressed: _useCustom,
                child: const Text('Use this place'),
              ),
            ],
          ),
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pick a place', style: context.text.titleLarge),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.add_location_alt_outlined,
                color: context.colors.primary,
              ),
              title: const Text('Somewhere else'),
              onTap: () => setState(() => _isCustom = true),
            ),
            for (final place in venues)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.place_outlined),
                title: Text(place.name),
                subtitle: Text(place.address),
                trailing: Text(context.distanceTo(place)),
                onTap: () => context.pop(place),
              ),
          ],
        );
}
