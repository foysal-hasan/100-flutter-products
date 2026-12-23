import 'package:fuelmate/core/core.dart';

import '../../domain/vehicle.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../pages/vehicle_form_page.dart';

/// Tab scaffold whose title switches the active vehicle.
class VehicleScaffold extends StatelessWidget {
  const VehicleScaffold({
    super.key,
    required this.builder,
    this.actions = const [],
    this.fab,
  });

  final Widget Function(BuildContext context, VehicleView view) builder;
  final List<Widget> actions;

  /// Builds the floating button for the active vehicle.
  final Widget Function(Vehicle vehicle)? fab;

  @override
  Widget build(BuildContext context) {
    final view = context.watchVehicle();
    return Scaffold(
      appBar: AppBar(
        title: view == null
            ? const Text('FuelMate')
            : _VehicleSwitch(current: view.vehicle),
        actions: actions,
      ),
      floatingActionButton: view == null ? null : fab?.call(view.vehicle),
      body: CollectionView<Vehicle>(
        empty: EmptyState(
          icon: Icons.garage_outlined,
          title: 'Your garage is empty',
          message: 'Add a vehicle to start its log.',
          actionLabel: 'Add vehicle',
          onAction: () => context.push<void>(const VehicleFormPage()),
        ),
        builder: (context, _) =>
            view == null ? const SizedBox.shrink() : builder(context, view),
      ),
    );
  }
}

class _VehicleSwitch extends StatelessWidget {
  const _VehicleSwitch({required this.current});

  final Vehicle current;

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: 'Switch vehicle',
    initialValue: current.id,
    onSelected: context.read<PrefsCubit>().selectVehicle,
    itemBuilder: (context) => [
      for (final v in context.read<CollectionCubit<Vehicle>>().items)
        PopupMenuItem(value: v.id, child: Text('${v.name}, ${v.plate}')),
    ],
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(current.name, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 2),
          const Icon(Icons.expand_more_rounded),
        ],
      ),
    ),
  );
}
