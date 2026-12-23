import 'package:fuelmate/core/core.dart';

import '../../domain/trip.dart';
import '../../domain/vehicle.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/common.dart';
import '../widgets/form_fields.dart';

/// Logs a trip, or edits [trip] when given.
class TripFormPage extends StatefulWidget {
  const TripFormPage({super.key, required this.vehicleId, this.trip});

  final String vehicleId;
  final Trip? trip;

  @override
  State<TripFormPage> createState() => _TripFormPageState();
}

class _TripFormPageState extends State<TripFormPage> {
  final _form = GlobalKey<FormState>();
  late final Prefs _prefs = context.read<PrefsCubit>().state;
  late final _from = TextEditingController(text: widget.trip?.from);
  late final _to = TextEditingController(text: widget.trip?.to);
  late final _notes = TextEditingController(text: widget.trip?.notes);
  late final _start = TextEditingController(
    text: _shown(widget.trip?.startOdometer),
  );
  late final _end = TextEditingController(
    text: _shown(widget.trip?.endOdometer),
  );
  late TripPurpose _purpose = widget.trip?.purpose ?? TripPurpose.business;
  late DateTime _date = widget.trip?.date ?? DateTime.now();

  String _shown(int? km) => fieldNumber(
    km == null ? null : _prefs.units.distanceFromKm(km),
    decimals: 0,
  );

  int _km(TextEditingController field) =>
      _prefs.units.distanceToKm(double.tryParse(field.text) ?? 0).round();

  @override
  void dispose() {
    for (final c in [_from, _to, _notes, _start, _end]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _endError(double _, VehicleView view) {
    final start = _km(_start);
    final end = _km(_end);
    if (end <= start) return 'Must be higher than the start';
    final clash = overlappingTrip(
      view.trips.where((t) => t.id != widget.trip?.id),
      start,
      end,
    );
    return clash == null
        ? null
        : 'Overlaps ${clash.from} to ${clash.to} on '
              '${Fmt.dayMonth(clash.date)}';
  }

  void _swap() {
    final from = _from.text;
    _from.text = _to.text;
    _to.text = from;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final trip = Trip(
      id: widget.trip?.id ?? newId(),
      vehicleId: widget.vehicleId,
      date: _date,
      from: _from.text.trim(),
      to: _to.text.trim(),
      startOdometer: _km(_start),
      endOdometer: _km(_end),
      purpose: _purpose,
      notes: _notes.text.trim(),
    );
    final cubit = context.read<CollectionCubit<Trip>>();
    widget.trip == null ? cubit.add(trip) : cubit.update(trip);
    context
      ..pop<void>()
      ..toast('${_prefs.units.distance(trip.km)} saved');
  }

  @override
  Widget build(BuildContext context) {
    final view = context.watchView(
      context.read<CollectionCubit<Vehicle>>().byId(widget.vehicleId)!,
    );
    final units = _prefs.units;
    return FormScaffold(
      title: widget.trip == null ? 'New trip' : 'Edit trip',
      formKey: _form,
      onSave: _save,
      deleteLabel: 'Delete trip',
      onDelete: widget.trip == null
          ? null
          : () => context
              ..removeWithUndo<Trip>(widget.trip!, 'Trip deleted')
              ..pop<void>(),
      children: [
        SegmentedButton<TripPurpose>(
          showSelectedIcon: false,
          segments: [
            for (final purpose in TripPurpose.values)
              ButtonSegment(value: purpose, label: Text(purpose.label)),
          ],
          selected: {_purpose},
          onSelectionChanged: (v) => setState(() => _purpose = v.first),
        ),
        TextFormField(
          controller: _from,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: 'From',
            suffixIcon: IconButton(
              tooltip: 'Swap places',
              onPressed: _swap,
              icon: const Icon(Icons.swap_vert_rounded),
            ),
          ),
        ),
        TextFormField(
          controller: _to,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'To'),
        ),
        DateField(
          label: 'Date',
          value: _date,
          onChanged: (date) => setState(() => _date = date),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: NumberField(
                controller: _start,
                label: 'Start',
                unit: units.distanceUnit,
                isWhole: true,
              ),
            ),
            Expanded(
              child: NumberField(
                controller: _end,
                label: 'End',
                unit: units.distanceUnit,
                isWhole: true,
                validator: (value) => _endError(value, view),
              ),
            ),
          ],
        ),
        if (widget.trip == null)
          Align(
            alignment: Alignment.centerLeft,
            child: ActionChip(
              label: Text('Start at ${units.distance(view.odometer)}'),
              onPressed: () => _start.text = _shown(view.odometer),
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
