import 'package:fleetview/core/core.dart';

import '../../domain/driver.dart';
import '../../domain/geo.dart';
import '../../domain/trip.dart';
import '../../domain/vehicle.dart';
import '../fleet_scope.dart';

/// Plans or edits a trip and checks it against every dispatch rule live.
class TripFormPage extends StatefulWidget {
  const TripFormPage({super.key, this.trip, this.vehicleId});

  final Trip? trip;
  final String? vehicleId;

  @override
  State<TripFormPage> createState() => _TripFormPageState();
}

class _TripFormPageState extends State<TripFormPage> {
  final _form = GlobalKey<FormState>();
  late final _cargo = TextEditingController(text: widget.trip?.cargo);
  late final _weight = TextEditingController(
    text: widget.trip == null ? '' : '${widget.trip!.weightKg}',
  )..addListener(() => setState(() {}));
  late String _vehicleId =
      widget.trip?.vehicleId ??
      widget.vehicleId ??
      Fleet.read(context).vehicles.first.id;
  late String _driverId = widget.trip?.driverId ?? _usualDriver(_vehicleId);
  late String _from = widget.trip?.fromId ?? 'depot';
  late String _to = widget.trip?.toId ?? 'port';
  late DateTime _depart = widget.trip?.departAt ?? _nextHour();

  @override
  void dispose() {
    _cargo.dispose();
    _weight.dispose();
    super.dispose();
  }

  static DateTime _nextHour() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, now.hour + 1);
  }

  String _usualDriver(String vehicleId) {
    final fleet = Fleet.read(context);
    final usual = fleet.vehicle(vehicleId)?.driverId ?? '';
    return usual.isEmpty ? fleet.drivers.first.id : usual;
  }

  Trip _draft(String id) => Trip(
    id: id,
    vehicleId: _vehicleId,
    driverId: _driverId,
    fromId: _from,
    toId: _to,
    departAt: _depart,
    cargo: _cargo.text.trim(),
    weightKg:
        double.tryParse(_weight.text.trim().replaceAll(',', ''))?.round() ?? 0,
  );

  Future<void> _pickTime() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _depart.isBefore(now) ? now : _depart,
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_depart),
    );
    if (time == null || !mounted) return;
    setState(
      () => _depart = DateTime(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
      ),
    );
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final fleet = Fleet.read(context);
    final old = widget.trip;
    final trip = _draft(
      old?.id ?? nextNumber(fleet.trips.map((t) => t.id), from: 2000),
    );
    final cubit = context.read<CollectionCubit<Trip>>();
    old == null ? cubit.add(trip) : cubit.update(trip);
    context
      ..audit(
        old == null ? 'planned trip ${trip.id}' : 'changed trip ${trip.id}',
        vehicleId: trip.vehicleId,
      )
      ..pop<void>()
      ..toast('Trip ${trip.id} saved');
  }

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final vehicle = fleet.vehicle(_vehicleId);
    final driver = fleet.driver(_driverId);
    final trip = _draft(widget.trip?.id ?? '');
    final problems = vehicle == null || driver == null
        ? const ['Choose a vehicle and a driver.']
        : tripProblems(
            trip,
            vehicle: vehicle,
            driver: driver,
            trips: fleet.trips,
            maxDrivingHours: fleet.prefs.maxDrivingHours,
          );
    Map<String, String> placeNames() => {for (final p in places) p.id: p.name};
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.trip == null ? 'Plan a trip' : 'Edit trip ${widget.trip!.id}',
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: problems.isEmpty ? _save : null,
            child: const Text('Save trip'),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _Select(
              'From',
              _from,
              placeNames(),
              (v) => setState(() => _from = v),
            ),
            Align(
              child: IconButton(
                tooltip: 'Swap start and destination',
                onPressed: () => setState(() {
                  final from = _from;
                  _from = _to;
                  _to = from;
                }),
                icon: const Icon(Icons.swap_vert_rounded),
              ),
            ),
            _Select('To', _to, placeNames(), (v) => setState(() => _to = v)),
            const SizedBox(height: Gap.lg),
            Card(
              child: ListTile(
                leading: const Icon(Icons.schedule_rounded),
                title: Text('${Fmt.weekday(_depart)}, ${Fmt.time(_depart)}'),
                subtitle: Text(
                  'Arrives ${Fmt.time(trip.arriveAt)} after '
                  '${fleet.distance(trip.km)}',
                ),
                trailing: const Text('Change'),
                onTap: _pickTime,
              ),
            ),
            const SizedBox(height: Gap.lg),
            _Select(
              'Vehicle',
              _vehicleId,
              {
                for (final v in fleet.vehicles)
                  v.id: '${v.name} · ${Fmt.number(v.payloadKg)} kg',
              },
              (v) => setState(() {
                _vehicleId = v;
                _driverId = _usualDriver(v);
              }),
            ),
            const SizedBox(height: Gap.lg),
            _Select('Driver', _driverId, {
              for (final Driver d in fleet.drivers)
                d.id: '${d.name} · class ${d.licences.join(', ')}',
            }, (v) => setState(() => _driverId = v)),
            const SizedBox(height: Gap.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Gap.md,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _cargo,
                    validator: Validators.required,
                    decoration: const InputDecoration(labelText: 'Cargo'),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _weight,
                    validator: Validators.number(min: 0, max: 40000),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Weight',
                      suffixText: 'kg',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.xl),
            _Checks(problems, vehicle: vehicle),
          ],
        ),
      ),
    );
  }
}

class _Checks extends StatelessWidget {
  const _Checks(this.problems, {required this.vehicle});

  final List<String> problems;
  final Vehicle? vehicle;

  @override
  Widget build(BuildContext context) {
    final good = problems.isEmpty;
    final color = good ? const Color(0xFF16A34A) : context.colors.error;
    return AppCard(
      color: Color.alphaBlend(
        color.withValues(alpha: 0.10),
        context.colors.surfaceContainerLow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(
                good ? Icons.verified_outlined : Icons.report_outlined,
                color: color,
              ),
              Text(
                good ? 'Ready to dispatch' : 'Cannot dispatch yet',
                style: context.text.titleMedium,
              ),
            ],
          ),
          if (good)
            const Text(
              'Licence, driving hours, load, papers and calendar are fine.',
            ),
          for (final p in problems) Text(p),
        ],
      ),
    );
  }
}

class _Select extends StatelessWidget {
  const _Select(this.label, this.value, this.options, this.onChanged);

  final String label;
  final String value;
  final Map<String, String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    key: ValueKey('$label-$value'),
    initialValue: options.containsKey(value) ? value : null,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final MapEntry(:key, value: text) in options.entries)
        DropdownMenuItem(
          value: key,
          child: Text(text, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (v) => onChanged(v!),
  );
}
