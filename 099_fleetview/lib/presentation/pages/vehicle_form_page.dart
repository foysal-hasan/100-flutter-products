import 'package:fleetview/core/core.dart';

import '../../domain/vehicle.dart';
import '../fleet_scope.dart';

class VehicleFormPage extends StatefulWidget {
  const VehicleFormPage({super.key, this.vehicle});

  final Vehicle? vehicle;

  @override
  State<VehicleFormPage> createState() => _VehicleFormPageState();
}

class _VehicleFormPageState extends State<VehicleFormPage> {
  final _form = GlobalKey<FormState>();
  late final Vehicle? _old = widget.vehicle;
  late final _name = TextEditingController(text: _old?.name);
  late final _plate = TextEditingController(text: _old?.plate);
  late final _km = TextEditingController(text: '${_old?.odometer ?? 0}');
  late final _tank = TextEditingController(text: '${_old?.tank ?? 80}');
  late final _payload = TextEditingController(
    text: '${_old?.payloadKg ?? 1000}',
  );
  late final _interval = TextEditingController(
    text: '${_old?.serviceKm ?? 15000}',
  );
  late VehicleKind _kind = _old?.kind ?? VehicleKind.van;
  late int _months = _old?.serviceMonths ?? 12;

  @override
  void dispose() {
    for (final c in [_name, _plate, _km, _tank, _payload, _interval]) {
      c.dispose();
    }
    super.dispose();
  }

  int _int(TextEditingController c) =>
      double.parse(c.text.trim().replaceAll(',', '')).round();

  String? _validPlate(String? value) {
    final empty = Validators.required(value);
    if (empty != null) return empty;
    final plate = value!.trim().toUpperCase();
    final taken = Fleet.read(
      context,
    ).vehicles.any((v) => v.id != _old?.id && v.plate.toUpperCase() == plate);
    return taken ? 'Another vehicle has this plate' : null;
  }

  String? _validKm(String? value) =>
      Validators.number(min: 0, max: 3000000)(value) ??
      (_old != null && _int(_km) < _old.odometer
          ? 'Cannot go below ${Fmt.number(_old.odometer)}'
          : null);

  void _save() {
    if (!_form.currentState!.validate()) return;
    final now = DateTime.now();
    final year = DateTime(now.year + 1, now.month, now.day);
    final base =
        _old ??
        Vehicle(
          id: newId(),
          name: '',
          plate: '',
          kind: _kind,
          odometer: 0,
          servicedKm: _int(_km),
          servicedAt: now,
          papers: {for (final p in Paper.values) p: year},
        );
    final vehicle = base.copyWith(
      name: _name.text.trim(),
      plate: _plate.text.trim().toUpperCase(),
      kind: _kind,
      odometer: _int(_km),
      tank: _int(_tank),
      payloadKg: _int(_payload),
      serviceKm: _int(_interval),
      serviceMonths: _months,
    );
    if (_old == null) {
      context.read<CollectionCubit<Vehicle>>().add(vehicle);
      context
        ..audit('added ${vehicle.name}', vehicleId: vehicle.id)
        ..toast('${vehicle.name} added');
    } else if (vehicle != _old) {
      context.saveVehicle(vehicle, _old, 'edited ${vehicle.name}');
    }
    context.pop<void>();
  }

  Future<void> _retire() async {
    final fleet = Fleet.read(context);
    final vehicle = _old!;
    if (fleet.trips.any((t) => t.vehicleId == vehicle.id && t.isOpen)) {
      context.toast('Finish or cancel its open trips first');
      return;
    }
    final sure = await context.confirm(
      title: 'Retire ${vehicle.name}?',
      message: 'It leaves the fleet. Trips and costs stay in the reports.',
      action: 'Retire',
    );
    if (!sure || !mounted) return;
    final cubit = context.read<CollectionCubit<Vehicle>>();
    await cubit.remove(vehicle.id);
    if (!mounted) return;
    context
      ..audit('retired ${vehicle.name}', vehicleId: vehicle.id)
      ..undoable('${vehicle.name} retired', () => cubit.add(vehicle));
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_old == null ? 'New vehicle' : 'Edit vehicle'),
      actions: [
        if (_old != null)
          IconButton(
            tooltip: 'Retire vehicle',
            onPressed: _retire,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
      ],
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ChoiceChips<VehicleKind>(
            values: VehicleKind.values,
            selected: _kind,
            labelOf: (k) => k.label,
            onSelected: (k) => setState(() => _kind = k),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'Drivers need a class ${_kind.licence} licence.',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: Gap.lg),
          for (final (left, right) in [
            (
              _Field(_name, 'Name', Validators.required),
              _Field(_plate, 'Plate', _validPlate),
            ),
            (
              _Field(_km, 'Odometer, km', _validKm, number: true),
              _Field(
                _payload,
                'Load limit, kg',
                Validators.number(min: 50, max: 40000),
                number: true,
              ),
            ),
            (
              _Field(
                _tank,
                'Tank, litres',
                Validators.number(min: 10, max: 1500),
                number: true,
              ),
              _Field(
                _interval,
                'Service every, km',
                Validators.number(min: 1000, max: 100000),
                number: true,
              ),
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.md,
                children: [
                  Expanded(child: left),
                  Expanded(child: right),
                ],
              ),
            ),
          Text('Or at least every', style: context.text.titleSmall),
          const SizedBox(height: Gap.sm),
          ChoiceChips<int>(
            values: const [6, 12, 18, 24],
            selected: _months,
            labelOf: (m) => '$m months',
            onSelected: (m) => setState(() => _months = m),
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(onPressed: _save, child: const Text('Save vehicle')),
        ],
      ),
    ),
  );
}

class _Field extends StatelessWidget {
  const _Field(
    this.controller,
    this.label,
    this.validator, {
    this.number = false,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String> validator;
  final bool number;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    validator: validator,
    keyboardType: number ? TextInputType.number : TextInputType.text,
    decoration: InputDecoration(labelText: label, errorMaxLines: 2),
  );
}
