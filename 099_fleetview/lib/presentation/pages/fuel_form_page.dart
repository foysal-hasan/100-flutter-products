import 'package:fleetview/core/core.dart';

import '../../domain/fuel.dart';
import '../../domain/vehicle.dart';
import '../fleet_scope.dart';

class FuelFormPage extends StatefulWidget {
  const FuelFormPage({super.key, this.vehicleId});

  final String? vehicleId;

  @override
  State<FuelFormPage> createState() => _FuelFormPageState();
}

class _FuelFormPageState extends State<FuelFormPage> {
  final _form = GlobalKey<FormState>();
  final _litres = TextEditingController();
  final _cost = TextEditingController();
  late String _vehicleId =
      widget.vehicleId ?? Fleet.read(context).vehicles.first.id;
  late final _km = TextEditingController(
    text: '${Fleet.read(context).vehicle(_vehicleId)?.odometer ?? 0}',
  );
  bool _full = true;

  @override
  void initState() {
    super.initState();
    _litres.addListener(() => setState(() {}));
    _cost.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _litres.dispose();
    _cost.dispose();
    _km.dispose();
    super.dispose();
  }

  static double? _number(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', ''));

  String? _validLitres(Vehicle vehicle, String? value) =>
      Validators.number(min: 1)(value) ??
      (_number(_litres)! > vehicle.tank * 1.05
          ? 'The tank holds ${vehicle.tank} L'
          : null);

  String? _validKm(Fleet fleet, String? value) =>
      Validators.number(min: 0)(value) ??
      odometerProblem(
        _number(_km)!.round(),
        DateTime.now(),
        fleet.fuelOf(_vehicleId),
      );

  void _save(Vehicle vehicle) {
    if (!_form.currentState!.validate()) return;
    final litres = _number(_litres)!;
    final km = _number(_km)!.round();
    context.read<CollectionCubit<FuelLog>>().add(
      FuelLog(
        id: newId(),
        vehicleId: vehicle.id,
        date: DateTime.now(),
        litres: litres,
        cents: (_number(_cost)! * 100).round(),
        odometer: km,
        isFull: _full,
      ),
    );
    context.read<CollectionCubit<Vehicle>>().update(
      vehicle.copyWith(
        fuel: _full
            ? 1
            : (vehicle.fuel + litres / vehicle.tank).clamp(0.0, 1.0),
        odometer: km > vehicle.odometer ? km : null,
      ),
    );
    context
      ..audit(
        'filled ${litres.toStringAsFixed(1)} L into ${vehicle.name}',
        vehicleId: vehicle.id,
      )
      ..pop<void>()
      ..toast('Fill saved');
  }

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final vehicle = fleet.vehicle(_vehicleId)!;
    final litres = _number(_litres);
    final cost = _number(_cost);
    return Scaffold(
      appBar: AppBar(title: const Text('Record fuel')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _vehicleId,
              decoration: const InputDecoration(labelText: 'Vehicle'),
              items: [
                for (final v in fleet.vehicles)
                  DropdownMenuItem(value: v.id, child: Text(v.name)),
              ],
              onChanged: (id) => setState(() {
                _vehicleId = id!;
                _km.text = '${fleet.vehicle(id)!.odometer}';
              }),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _km,
              validator: (v) => _validKm(fleet, v),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Odometer',
                suffixText: 'km',
              ),
            ),
            const SizedBox(height: Gap.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Gap.md,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _litres,
                    validator: (v) => _validLitres(vehicle, v),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Fuel',
                      suffixText: 'L',
                    ),
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _cost,
                    validator: Validators.number(min: 0.01, max: 10000),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Total paid',
                      prefixText: r'$ ',
                    ),
                  ),
                ),
              ],
            ),
            if (litres != null && litres > 0 && cost != null) ...[
              const SizedBox(height: Gap.sm),
              Text(
                '${Fmt.money(cost / litres, decimals: 3)} a litre',
                style: context.text.bodySmall,
              ),
            ],
            const SizedBox(height: Gap.lg),
            Card(
              child: SwitchListTile(
                title: const Text('Filled to the top'),
                subtitle: const Text('Consumption is measured between these'),
                value: _full,
                onChanged: (v) => setState(() => _full = v),
              ),
            ),
            const SizedBox(height: Gap.xl),
            FilledButton(
              onPressed: () => _save(vehicle),
              child: const Text('Save fill'),
            ),
          ],
        ),
      ),
    );
  }
}
