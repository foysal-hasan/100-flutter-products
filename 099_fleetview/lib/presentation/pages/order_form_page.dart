import 'package:fleetview/core/core.dart';

import '../../domain/trip.dart';
import '../../domain/vehicle.dart';
import '../../domain/workshop.dart';
import '../fleet_scope.dart';

class OrderFormPage extends StatefulWidget {
  const OrderFormPage({super.key, this.vehicleId, this.isService = false});

  final String? vehicleId;
  final bool isService;

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text: widget.isService ? 'Scheduled service' : '',
  );
  final _note = TextEditingController();
  late String _vehicleId =
      widget.vehicleId ?? Fleet.read(context).vehicles.first.id;
  late bool _service = widget.isService;
  bool _grounds = false;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final fleet = Fleet.read(context);
    final vehicle = fleet.vehicle(_vehicleId)!;
    final order = WorkOrder(
      id: nextNumber(fleet.orders.map((o) => o.id), from: 500),
      vehicleId: _vehicleId,
      title: _title.text.trim(),
      note: _note.text.trim(),
      createdAt: DateTime.now(),
      isService: _service,
      grounds: _grounds,
    );
    context.read<CollectionCubit<WorkOrder>>().add(order);
    if (_grounds && !vehicle.inWorkshop) {
      context.read<CollectionCubit<Vehicle>>().update(
        vehicle.copyWith(inWorkshop: true),
      );
    }
    context
      ..audit('opened order ${order.id}', vehicleId: _vehicleId)
      ..pop<void>()
      ..toast('Order ${order.id} opened');
  }

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final driving = activeTrip(_vehicleId, fleet.trips) != null;
    return Scaffold(
      appBar: AppBar(title: const Text('New work order')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _vehicleId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Vehicle'),
              items: [
                for (final v in fleet.vehicles)
                  DropdownMenuItem(
                    value: v.id,
                    child: Text('${v.name} · ${v.plate}'),
                  ),
              ],
              onChanged: (v) => setState(() {
                _vehicleId = v!;
                _grounds = false;
              }),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _title,
              validator: Validators.required,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'What is wrong?'),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _note,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: Gap.lg),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('This is a scheduled service'),
                    subtitle: const Text('Finishing it restarts the interval'),
                    value: _service,
                    onChanged: (v) => setState(() => _service = v),
                  ),
                  const Divider(indent: 16),
                  SwitchListTile(
                    title: const Text('Take it off the road'),
                    subtitle: Text(
                      driving
                          ? 'It is on a trip. Confirm the delivery first.'
                          : 'It cannot be planned until this is done',
                    ),
                    value: _grounds,
                    onChanged: driving
                        ? null
                        : (v) => setState(() => _grounds = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.xl),
            FilledButton(onPressed: _save, child: const Text('Open order')),
          ],
        ),
      ),
    );
  }
}
