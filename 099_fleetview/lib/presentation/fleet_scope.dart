import 'package:fleetview/core/core.dart';

import '../domain/audit.dart';
import '../domain/driver.dart';
import '../domain/fuel.dart';
import '../domain/trip.dart';
import '../domain/vehicle.dart';
import '../domain/workshop.dart';
import 'cubits/prefs_cubit.dart';

/// The collections joined for the pages. Use [Fleet.watch] in `build` and
/// [Fleet.read] in callbacks.
class Fleet {
  Fleet._(List<T> Function<T extends Entity>() items, this.prefs, this.myName)
    : vehicles = items<Vehicle>(),
      drivers = items<Driver>(),
      trips = items<Trip>(),
      orders = items<WorkOrder>(),
      fuel = items<FuelLog>(),
      inspections = items<Inspection>(),
      safety = items<SafetyEvent>();

  factory Fleet.watch(BuildContext context) => Fleet._(
    <T extends Entity>() => context.watch<CollectionCubit<T>>().items,
    context.watch<PrefsCubit>().state,
    context.watch<AccountCubit>().state.user?.name ?? 'Dispatcher',
  );

  factory Fleet.read(BuildContext context) => Fleet._(
    <T extends Entity>() => context.read<CollectionCubit<T>>().items,
    context.read<PrefsCubit>().state,
    context.read<AccountCubit>().state.user?.name ?? 'Dispatcher',
  );

  final List<Vehicle> vehicles;
  final List<Driver> drivers;
  final List<Trip> trips;
  final List<WorkOrder> orders;
  final List<FuelLog> fuel;
  final List<Inspection> inspections;
  final List<SafetyEvent> safety;
  final FleetPrefs prefs;
  final String myName;

  bool can(Permission permission) => prefs.role.can(permission);

  Vehicle? vehicle(String id) => vehicles.where((v) => v.id == id).firstOrNull;
  Driver? driver(String id) => drivers.where((d) => d.id == id).firstOrNull;
  Trip? trip(String id) => trips.where((t) => t.id == id).firstOrNull;
  WorkOrder? order(String id) => orders.where((o) => o.id == id).firstOrNull;

  String vehicleName(String id) => vehicle(id)?.name ?? 'Retired vehicle';
  String driverName(String id) =>
      id.isEmpty ? 'No driver' : driver(id)?.name ?? 'Former driver';

  VehicleState stateOf(Vehicle v) => vehicleState(v, trips);

  List<FuelLog> fuelOf(String vehicleId) =>
      fuel.where((l) => l.vehicleId == vehicleId).toList();

  int scoreOf(String driverId) => safetyScore(driverId, safety, DateTime.now());

  String distance(num km) =>
      prefs.miles ? '${Fmt.number(km * 0.621371)} mi' : '${Fmt.number(km)} km';

  List<FleetAlert> get alerts => fleetAlerts(
    vehicles: vehicles,
    drivers: drivers,
    trips: trips,
    orders: orders,
    safety: safety,
    approvalCents: prefs.approvalCents,
    now: DateTime.now(),
  );

  int get unseenAlerts =>
      alerts.where((a) => !prefs.seenAlerts.contains(a.id)).length;
}

extension FleetActions on BuildContext {
  void audit(String text, {String vehicleId = ''}) =>
      read<CollectionCubit<AuditEntry>>().add(
        AuditEntry(
          id: newId(),
          at: DateTime.now(),
          actor: Fleet.read(this).myName,
          text: text,
          vehicleId: vehicleId,
        ),
      );

  /// Saves a vehicle change with an audit line and an undo action.
  void saveVehicle(Vehicle next, Vehicle previous, String text) {
    final cubit = read<CollectionCubit<Vehicle>>()..update(next);
    audit(text, vehicleId: next.id);
    undoable('Saved', () {
      cubit.update(previous);
      audit('undid: $text', vehicleId: next.id);
    });
  }

  void undoable(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4),
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );

  void startTrip(Trip trip) {
    final now = DateTime.now();
    read<CollectionCubit<Trip>>().update(
      trip.copyWith(status: TripStatus.driving, startedAt: now),
    );
    audit('started trip ${trip.id}', vehicleId: trip.vehicleId);
    toast('Trip ${trip.id} is on the road');
  }

  /// Confirms delivery and moves the vehicle, its odometer and its tank on.
  void deliverTrip(Trip trip, String receivedBy) {
    read<CollectionCubit<Trip>>().update(
      trip.copyWith(
        status: TripStatus.delivered,
        deliveredAt: DateTime.now(),
        receivedBy: receivedBy,
      ),
    );
    final fleet = Fleet.read(this);
    final vehicle = fleet.vehicle(trip.vehicleId);
    if (vehicle != null) {
      final rate =
          averageConsumption(consumption(fleet.fuelOf(vehicle.id))) ?? 20;
      final used = trip.km * rate / 100 / vehicle.tank;
      read<CollectionCubit<Vehicle>>().update(
        vehicle.copyWith(
          placeId: trip.toId,
          odometer: vehicle.odometer + trip.km.round(),
          fuel: (vehicle.fuel - used).clamp(0.0, 1.0),
        ),
      );
    }
    audit(
      'delivered trip ${trip.id}, signed by $receivedBy',
      vehicleId: trip.vehicleId,
    );
    toast('Trip ${trip.id} delivered');
  }

  void closeOrder(WorkOrder order, Vehicle vehicle) {
    final (done, next) = finishOrder(
      order,
      vehicle,
      Fleet.read(this).orders,
      DateTime.now(),
    );
    read<CollectionCubit<WorkOrder>>().update(done);
    read<CollectionCubit<Vehicle>>().update(next);
    audit('finished order ${order.id}', vehicleId: vehicle.id);
    toast(
      next.inWorkshop
          ? 'Done. Another order keeps ${vehicle.name} in the workshop.'
          : '${vehicle.name} is ready to drive',
    );
  }
}
