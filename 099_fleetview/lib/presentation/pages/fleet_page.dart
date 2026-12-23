import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/driver.dart';
import '../../domain/vehicle.dart';
import '../fleet_scope.dart';
import '../widgets/fleet_widgets.dart';
import '../widgets/tone.dart';
import 'driver_form_page.dart';
import 'driver_page.dart';
import 'vehicle_form_page.dart';

enum _Sort {
  name('Name'),
  service('Service due'),
  fuel('Lowest fuel'),
  distance('Highest mileage');

  const _Sort(this.label);

  final String label;
}

/// Vehicles and drivers.
class FleetPage extends StatefulWidget {
  const FleetPage({super.key});

  @override
  State<FleetPage> createState() => _FleetPageState();
}

class _FleetPageState extends State<FleetPage>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this)
    ..addListener(() => setState(() {}));
  final _search = TextEditingController();
  VehicleKind? _kind;
  _Sort _sort = _Sort.name;

  @override
  void dispose() {
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _kind = null;
  });

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final onVehicles = _tabs.index == 0;
    final query = _search.text.trim().toLowerCase();
    final vehicles =
        fleet.vehicles
            .where(
              (v) =>
                  (_kind == null || v.kind == _kind) &&
                  '${v.name} ${v.plate} ${fleet.driverName(v.driverId)}'
                      .toLowerCase()
                      .contains(query),
            )
            .toList()
          ..sort(
            (a, b) => switch (_sort) {
              _Sort.name => a.name.compareTo(b.name),
              _Sort.service => a.kmToService.compareTo(b.kmToService),
              _Sort.fuel => a.fuel.compareTo(b.fuel),
              _Sort.distance => b.odometer.compareTo(a.odometer),
            },
          );
    final drivers = fleet.drivers
        .where((d) => '${d.name} ${d.phone}'.toLowerCase().contains(query))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fleet'),
        actions: [
          if (onVehicles)
            PopupMenuButton<_Sort>(
              tooltip: 'Sort',
              icon: const Icon(Icons.swap_vert_rounded),
              initialValue: _sort,
              onSelected: (s) => setState(() => _sort = s),
              itemBuilder: (_) => [
                for (final s in _Sort.values)
                  PopupMenuItem(value: s, child: Text(s.label)),
              ],
            ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: 'Vehicles ${fleet.vehicles.length}'),
            Tab(text: 'Drivers ${fleet.drivers.length}'),
          ],
        ),
      ),
      floatingActionButton: fleet.can(Permission.manageFleet)
          ? FloatingActionButton.extended(
              heroTag: 'fleet_add',
              onPressed: () => context.push<void>(
                onVehicles ? const VehicleFormPage() : const DriverFormPage(),
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(onVehicles ? 'Vehicle' : 'Driver'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: SearchField(
              controller: _search,
              hint: onVehicles ? 'Name, plate or driver' : 'Name or phone',
              onChanged: (_) => setState(() {}),
            ),
          ),
          if (onVehicles)
            ChoiceChips<VehicleKind?>(
              values: const [null, ...VehicleKind.values],
              selected: _kind,
              labelOf: (k) => k?.label ?? 'All',
              padding: const EdgeInsets.symmetric(horizontal: 16),
              onSelected: (k) => setState(() => _kind = k),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                CollectionView<Vehicle>(
                  builder: (context, _) => vehicles.isEmpty
                      ? _NoMatch(_clear)
                      : ListView.separated(
                          padding: const EdgeInsets.only(top: 6, bottom: 96),
                          itemCount: vehicles.length,
                          separatorBuilder: (_, _) => const Divider(indent: 76),
                          itemBuilder: (_, i) => VehicleRow(vehicles[i]),
                        ),
                ),
                CollectionView<Driver>(
                  builder: (context, _) => drivers.isEmpty
                      ? _NoMatch(_clear)
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 96),
                          itemCount: drivers.length,
                          separatorBuilder: (_, _) => const Divider(indent: 76),
                          itemBuilder: (_, i) => _DriverRow(drivers[i]),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch(this.onClear);

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.search_off_rounded,
    title: 'No match',
    message: 'Try another word or vehicle type.',
    actionLabel: 'Clear filters',
    onAction: onClear,
  );
}

class _DriverRow extends StatelessWidget {
  const _DriverRow(this.driver);

  final Driver driver;

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final vehicle = fleet.vehicles
        .where((v) => v.driverId == driver.id)
        .firstOrNull;
    final score = fleet.scoreOf(driver.id);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Avatar(driver.name),
      title: Text(driver.name),
      subtitle: Text(
        driver.onLeave
            ? 'On leave'
            : '${vehicle?.name ?? 'No fixed vehicle'} · '
                  'class ${driver.licences.join(', ')}',
      ),
      trailing: Pill(
        '$score',
        icon: Icons.shield_outlined,
        color: context.tone(scoreColor(score)),
      ),
      onTap: () => context.push<void>(DriverPage(id: driver.id)),
    );
  }
}

Color scoreColor(int score) => score >= 90
    ? const Color(0xFF16A34A)
    : score >= 80
    ? const Color(0xFFD97706)
    : const Color(0xFFDC2626);
