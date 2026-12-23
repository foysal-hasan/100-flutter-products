import 'package:fuelmate/core/core.dart';

import '../../domain/fuel.dart';
import '../../domain/odometer.dart';
import '../../domain/vehicle.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/form_fields.dart';

/// Logs a fill-up or charge, or edits [fill] when given.
class FillFormPage extends StatefulWidget {
  const FillFormPage({super.key, required this.vehicle, this.fill});

  final Vehicle vehicle;
  final FillUp? fill;

  @override
  State<FillFormPage> createState() => _FillFormPageState();
}

class _FillFormPageState extends State<FillFormPage> {
  final _form = GlobalKey<FormState>();
  late final Prefs _prefs = context.read<PrefsCubit>().state;
  late final FuelType _fuel = widget.vehicle.fuel;
  late final _odometer = TextEditingController(
    text: fieldNumber(
      _shown(widget.fill?.odometer, _prefs.units.distanceFromKm),
      decimals: 0,
    ),
  );
  late final _amount = TextEditingController(
    text: fieldNumber(
      _shown(
        widget.fill?.amount,
        (v) => _prefs.units.volumeFromLitres(v.toDouble(), _fuel),
      ),
    ),
  );
  late final _price = TextEditingController(
    text: fieldNumber(
      _shown(
        widget.fill?.unitPrice,
        (v) => _prefs.units.unitPriceFromLitres(v.toDouble(), _fuel),
      ),
      decimals: 3,
    ),
  );
  late final _total = TextEditingController(
    text: fieldNumber(_shown(widget.fill?.totalCents, (v) => v / 100)),
  );
  late final _station = TextEditingController(text: widget.fill?.station);
  late final _notes = TextEditingController(text: widget.fill?.notes);
  late DateTime _date = widget.fill?.date ?? DateTime.now();
  late bool _isFull = widget.fill?.isFull ?? true;
  late bool _missed = widget.fill?.missedPrevious ?? false;

  /// The two of amount, price and total typed last, oldest first.
  late final List<TextEditingController> _typed = [_amount, _price];

  static double? _shown(num? value, double Function(num) convert) =>
      value == null ? null : convert(value);

  @override
  void dispose() {
    for (final c in [_odometer, _amount, _price, _total, _station, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Fills in the field that was not typed.
  void _edited(TextEditingController field) {
    if (_typed.last != field) {
      _typed
        ..remove(field)
        ..add(field);
      if (_typed.length > 2) _typed.removeAt(0);
    }
    double? given(TextEditingController c) =>
        _typed.contains(c) ? double.tryParse(c.text) : null;
    final solved = solveFill(
      amount: given(_amount),
      unitPrice: given(_price),
      total: given(_total),
    );
    if (solved == null) return;
    if (!_typed.contains(_amount)) _amount.text = fieldNumber(solved.amount);
    if (!_typed.contains(_price)) {
      _price.text = fieldNumber(solved.unitPrice, decimals: 3);
    }
    if (!_typed.contains(_total)) {
      _total.text = fieldNumber(solved.totalCents / 100);
    }
  }

  String? _odometerError(double shown, List<Reading> readings) {
    final conflict = conflictingReading(
      readings: readings,
      date: _date,
      odometer: _prefs.units.distanceToKm(shown).round(),
      ignoreId: widget.fill?.id,
    );
    return conflict == null
        ? null
        : 'You logged ${_prefs.units.distance(conflict.odometer)} on '
              '${Fmt.dayMonth(conflict.date)}';
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final fill = FillUp(
      id: widget.fill?.id ?? newId(),
      vehicleId: widget.vehicle.id,
      date: _date,
      odometer: _prefs.units.distanceToKm(double.parse(_odometer.text)).round(),
      amount: _prefs.units.volumeToLitres(double.parse(_amount.text), _fuel),
      totalCents: (double.parse(_total.text) * 100).round(),
      station: _station.text.trim(),
      isFull: _isFull,
      missedPrevious: _missed,
      notes: _notes.text.trim(),
    );
    final cubit = context.read<CollectionCubit<FillUp>>();
    widget.fill == null ? cubit.add(fill) : cubit.update(fill);
    context
      ..pop<void>()
      ..toast(_fuel.isElectric ? 'Charge saved' : 'Fill-up saved');
  }

  @override
  Widget build(BuildContext context) {
    final view = context.watchView(widget.vehicle);
    final units = _prefs.units;
    final volume = units.volumeUnit(_fuel);
    final stations = stationStats(view.fills).map((s) => s.name).take(5);
    return FormScaffold(
      title: widget.fill != null
          ? 'Edit entry'
          : _fuel.isElectric
          ? 'New charge'
          : 'New fill-up',
      formKey: _form,
      onSave: _save,
      children: [
        DateField(
          label: 'Date',
          value: _date,
          onChanged: (date) => setState(() => _date = date),
        ),
        NumberField(
          controller: _odometer,
          label: 'Odometer',
          unit: units.distanceUnit,
          helper: 'Last known: ${units.distance(view.odometer)}',
          isWhole: true,
          min: 1,
          validator: (value) => _odometerError(value, view.readings),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: NumberField(
                controller: _amount,
                label: 'Amount',
                unit: volume,
                min: 0.1,
                max: 1000,
                onChanged: (_) => _edited(_amount),
              ),
            ),
            Expanded(
              child: NumberField(
                controller: _price,
                label: 'Price per $volume',
                min: 0.001,
                max: 1000,
                onChanged: (_) => _edited(_price),
              ),
            ),
          ],
        ),
        NumberField(
          controller: _total,
          label: 'Total paid',
          unit: _prefs.symbol,
          helper: 'Type any two, the third is worked out',
          min: 0.01,
          max: 100000,
          onChanged: (_) => _edited(_total),
        ),
        TextFormField(
          controller: _station,
          validator: Validators.required,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: _fuel.isElectric ? 'Charger' : 'Station',
          ),
        ),
        if (stations.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final name in stations)
                ActionChip(
                  label: Text(name),
                  onPressed: () => setState(() => _station.text = name),
                ),
            ],
          ),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: Text(_fuel.isElectric ? 'Charged to full' : 'Full tank'),
                subtitle: const Text('Needed to measure consumption'),
                value: _isFull,
                onChanged: (v) => setState(() => _isFull = v),
              ),
              const Divider(indent: 16),
              SwitchListTile(
                title: const Text('I missed an entry before this'),
                subtitle: const Text('Skips the distance since the last one'),
                value: _missed,
                onChanged: (v) => setState(() => _missed = v),
              ),
            ],
          ),
        ),
        TextFormField(
          controller: _notes,
          maxLines: 2,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Notes'),
        ),
      ],
    );
  }
}
