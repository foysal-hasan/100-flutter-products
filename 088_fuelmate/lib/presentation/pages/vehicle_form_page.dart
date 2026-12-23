import 'package:fuelmate/core/core.dart';

import '../../domain/vehicle.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/form_fields.dart';
import '../widgets/vehicle_art.dart';

/// Adds a vehicle, or edits [vehicle] when given.
class VehicleFormPage extends StatefulWidget {
  const VehicleFormPage({super.key, this.vehicle});

  final Vehicle? vehicle;

  @override
  State<VehicleFormPage> createState() => _VehicleFormPageState();
}

class _VehicleFormPageState extends State<VehicleFormPage> {
  static const _colors = [
    0xFFDC2626,
    0xFFE08A00,
    0xFF15803D,
    0xFF0E9F8E,
    0xFF2563EB,
    0xFF475569,
    0xFF27272A,
    0xFFD4D4D8,
  ];

  final _form = GlobalKey<FormState>();
  late final Prefs _prefs = context.read<PrefsCubit>().state;
  late final _name = TextEditingController(text: widget.vehicle?.name);
  late final _plate = TextEditingController(text: widget.vehicle?.plate);
  late final _model = TextEditingController(text: widget.vehicle?.model);
  late final _year = TextEditingController(
    text: '${widget.vehicle?.year ?? DateTime.now().year}',
  );
  late FuelType _fuel = widget.vehicle?.fuel ?? FuelType.petrol;
  late BodyStyle _body = widget.vehicle?.body ?? BodyStyle.hatchback;
  late int _color = widget.vehicle?.colorValue ?? _colors.first;
  late final _odometer = TextEditingController(
    text: widget.vehicle == null
        ? ''
        : fieldNumber(
            _prefs.units.distanceFromKm(widget.vehicle!.startOdometer),
            decimals: 0,
          ),
  );
  late final _capacity = TextEditingController(
    text: widget.vehicle == null
        ? ''
        : fieldNumber(
            _prefs.units.volumeFromLitres(widget.vehicle!.capacity, _fuel),
          ),
  );

  @override
  void dispose() {
    for (final c in [_name, _plate, _model, _year, _odometer, _capacity]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final vehicle = Vehicle(
      id: widget.vehicle?.id ?? newId(),
      name: _name.text.trim(),
      plate: _plate.text.trim().toUpperCase(),
      model: _model.text.trim(),
      year: int.parse(_year.text),
      startOdometer: _prefs.units
          .distanceToKm(double.parse(_odometer.text))
          .round(),
      capacity: _prefs.units.volumeToLitres(
        double.parse(_capacity.text),
        _fuel,
      ),
      fuel: _fuel,
      body: _body,
      colorValue: _color,
    );
    final cubit = context.read<CollectionCubit<Vehicle>>();
    if (widget.vehicle == null) {
      cubit.add(vehicle);
      context.read<PrefsCubit>().selectVehicle(vehicle.id);
    } else {
      cubit.update(vehicle);
    }
    context
      ..pop<void>()
      ..toast('${vehicle.name} saved');
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: widget.vehicle == null ? 'New vehicle' : 'Edit vehicle',
    formKey: _form,
    onSave: _save,
    children: [
      Container(
        height: 132,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Color(_color).withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(18),
        ),
        child: VehicleArt(kind: _body, color: Color(_color), width: 200),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final color in _colors)
            Semantics(
              button: true,
              selected: color == _color,
              label: 'Vehicle colour',
              child: GestureDetector(
                onTap: () => setState(() => _color = color),
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: color == _color
                      ? context.colors.onSurface
                      : Colors.transparent,
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: Color(color),
                  ),
                ),
              ),
            ),
        ],
      ),
      ChoiceChips<BodyStyle>(
        values: BodyStyle.values,
        selected: _body,
        labelOf: (body) => body.label,
        onSelected: (body) => setState(() => _body = body),
      ),
      TextFormField(
        controller: _name,
        validator: Validators.required,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Nickname'),
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: _model,
              validator: Validators.required,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Model'),
            ),
          ),
          Expanded(
            flex: 2,
            child: NumberField(
              controller: _year,
              label: 'Year',
              isWhole: true,
              min: 1950,
              max: DateTime.now().year + 1,
            ),
          ),
        ],
      ),
      TextFormField(
        controller: _plate,
        validator: Validators.required,
        textCapitalization: TextCapitalization.characters,
        decoration: const InputDecoration(labelText: 'Plate'),
      ),
      ChoiceChips<FuelType>(
        values: FuelType.values,
        selected: _fuel,
        labelOf: (fuel) => fuel.label,
        onSelected: (fuel) => setState(() => _fuel = fuel),
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(
            child: NumberField(
              controller: _odometer,
              label: 'Odometer at start',
              unit: _prefs.units.distanceUnit,
              isWhole: true,
            ),
          ),
          Expanded(
            child: NumberField(
              controller: _capacity,
              label: _fuel.isElectric ? 'Battery' : 'Tank size',
              unit: _prefs.units.volumeUnit(_fuel),
              min: 1,
              max: 1000,
            ),
          ),
        ],
      ),
    ],
  );
}
