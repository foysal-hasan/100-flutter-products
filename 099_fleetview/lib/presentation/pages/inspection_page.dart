import 'package:fleetview/core/core.dart';

import '../../domain/trip.dart';
import '../../domain/vehicle.dart';
import '../../domain/workshop.dart';
import '../fleet_scope.dart';

/// Walk-round safety check. Failures open a work order; critical ones ground
/// the vehicle.
class InspectionPage extends StatefulWidget {
  const InspectionPage({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  State<InspectionPage> createState() => _InspectionPageState();
}

class _InspectionPageState extends State<InspectionPage> {
  final _results = <CheckItem, bool>{};
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final fleet = Fleet.read(context);
    final vehicle = fleet.vehicle(widget.vehicle.id) ?? widget.vehicle;
    final inspection = Inspection(
      id: newId(),
      vehicleId: vehicle.id,
      at: DateTime.now(),
      by: fleet.myName,
      failed: {
        for (final MapEntry(:key, :value) in _results.entries)
          if (!value) key,
      },
      note: _note.text.trim(),
    );
    final order = inspection.toOrder(
      nextNumber(fleet.orders.map((o) => o.id), from: 500),
    );
    final orders = context.read<CollectionCubit<WorkOrder>>();
    final vehicles = context.read<CollectionCubit<Vehicle>>();
    await context.read<CollectionCubit<Inspection>>().add(inspection);
    if (order != null) await orders.add(order);
    if (inspection.grounds) {
      await vehicles.update(vehicle.copyWith(inWorkshop: true));
    }
    if (!mounted) return;
    context
      ..audit(
        inspection.failed.isEmpty
            ? 'passed the check of ${vehicle.name}'
            : 'found ${inspection.failed.length} faults on ${vehicle.name}',
        vehicleId: vehicle.id,
      )
      ..pop<void>()
      ..toast(
        order == null
            ? '${vehicle.name} passed'
            : 'Order ${order.id} opened'
                  '${inspection.grounds ? ', vehicle off the road' : ''}',
      );
  }

  @override
  Widget build(BuildContext context) {
    final left = CheckItem.values.length - _results.length;
    final failed = _results.entries.where((e) => !e.value).map((e) => e.key);
    final grounds = failed.any((i) => i.critical);
    return Scaffold(
      appBar: AppBar(title: Text('Check ${widget.vehicle.name}')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: left > 0 ? null : _save,
            style: grounds
                ? FilledButton.styleFrom(
                    backgroundColor: context.colors.error,
                    foregroundColor: context.colors.onError,
                  )
                : null,
            child: Text(
              left > 0
                  ? '$left left to check'
                  : grounds
                  ? 'Save and take off the road'
                  : failed.isEmpty
                  ? 'All good, save'
                  : 'Save and open an order',
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          LinearProgressIndicator(
            value: _results.length / CheckItem.values.length,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
          const SizedBox(height: Gap.md),
          for (final item in CheckItem.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.label, style: context.text.titleSmall),
                        if (item.critical)
                          Text(
                            'Safety critical',
                            style: context.text.labelSmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _Answer(
                    label: '${item.label} is fine',
                    icon: Icons.check_rounded,
                    color: const Color(0xFF16A34A),
                    active: _results[item] == true,
                    onTap: () => setState(() => _results[item] = true),
                  ),
                  _Answer(
                    label: '${item.label} failed',
                    icon: Icons.close_rounded,
                    color: const Color(0xFFDC2626),
                    active: _results[item] == false,
                    onTap: () => setState(() => _results[item] = false),
                  ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: left == 0
                  ? null
                  : () => setState(() {
                      for (final i in CheckItem.values) {
                        _results.putIfAbsent(i, () => true);
                      }
                    }),
              child: const Text('Mark the rest as fine'),
            ),
          ),
          const SizedBox(height: Gap.sm),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer({
    required this.label,
    required this.icon,
    required this.color,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onTap,
    style: IconButton.styleFrom(
      fixedSize: const Size(52, 46),
      backgroundColor: active ? color : context.colors.surfaceContainerLow,
      foregroundColor: active ? Colors.white : context.colors.onSurfaceVariant,
      side: BorderSide(color: active ? color : context.colors.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    icon: Icon(icon),
  );
}
