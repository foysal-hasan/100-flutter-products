import 'package:fuelmate/core/core.dart';

import '../../domain/costs.dart';
import '../../domain/fuel.dart';
import '../../domain/notice.dart';
import '../../domain/odometer.dart' as odo;
import '../../domain/service.dart';
import '../../domain/trip.dart';
import '../../domain/vehicle.dart';
import 'prefs_cubit.dart';

/// Everything the screens need to know about one vehicle.
class VehicleView {
  VehicleView({
    required this.vehicle,
    required Iterable<FillUp> allFills,
    required Iterable<Expense> allExpenses,
    required Iterable<ServiceTask> allTasks,
    required Iterable<ServiceRecord> allRecords,
    required Iterable<Trip> allTrips,
    required Iterable<VehicleDocument> allDocuments,
    required this.now,
  }) : fills = fillUpsOf(allFills, vehicle.id),
       expenses = _newest(allExpenses, vehicle.id, (e) => e.vehicleId, _on),
       records = _newest(allRecords, vehicle.id, (r) => r.vehicleId, _at),
       trips = _newest(allTrips, vehicle.id, (t) => t.vehicleId, (t) => t.date),
       documents = allDocuments.where((d) => d.vehicleId == vehicle.id).toList()
         ..sort((a, b) => a.expiresOn.compareTo(b.expiresOn)),
       tasks = allTasks.where((t) => t.vehicleId == vehicle.id).toList();

  static DateTime _on(Expense e) => e.date;
  static DateTime _at(ServiceRecord r) => r.date;

  static List<T> _newest<T>(
    Iterable<T> all,
    String vehicleId,
    String Function(T) owner,
    DateTime Function(T) date,
  ) =>
      all.where((item) => owner(item) == vehicleId).toList()
        ..sort((a, b) => date(b).compareTo(date(a)));

  final Vehicle vehicle;
  final DateTime now;

  /// By odometer, lowest first.
  final List<FillUp> fills;

  /// Newest first.
  final List<Expense> expenses;
  final List<ServiceRecord> records;
  final List<Trip> trips;

  /// Soonest expiry first.
  final List<VehicleDocument> documents;
  final List<ServiceTask> tasks;

  late final List<FuelSegment> segments = fuelSegments(fills);
  late final double? average = averagePer100(segments);

  late final List<odo.Reading> readings = odo.readingsOf(
    vehicleId: vehicle.id,
    fills: fills,
    records: records,
    trips: trips,
  );

  late final int odometer = odo.currentOdometer(vehicle, readings);
  late final double pace = odo.kmPerDay(readings, now);

  late final int? range = remainingRange(
    fills: fills,
    capacity: vehicle.capacity,
    odometer: odometer,
  );

  /// Most worn first.
  late final List<ServiceStatus> services = [
    for (final task in tasks) ServiceStatus(task, odometer: odometer, now: now),
  ]..sort((a, b) => b.wear.compareTo(a.wear));

  late final List<Cost> costs = costsOf(
    vehicleId: vehicle.id,
    fills: fills,
    records: records,
    expenses: expenses,
  );

  int get spentThisMonth => monthlyTotals(costs, now, months: 1).single.$2;

  /// Running cost in cents per km since tracking began.
  double? get centsPerKm {
    final km = odometer - vehicle.startOdometer;
    return km <= 0 ? null : totalOf(costs) / km;
  }

  List<Notice> notices(Prefs prefs) => buildNotices(
    vehicle: vehicle,
    services: services,
    documents: documents,
    spentThisMonthCents: spentThisMonth,
    budgetCents: prefs.budgetCents,
    warnDays: prefs.warnDays,
    now: now,
  );
}

extension VehicleViewContext on BuildContext {
  /// The selected vehicle, or null while the garage is empty. Rebuilds the
  /// caller when anything about it changes.
  VehicleView? watchVehicle() {
    final vehicles = watch<CollectionCubit<Vehicle>>().items;
    final id = prefs.vehicleId;
    final vehicle =
        vehicles.where((v) => v.id == id).firstOrNull ?? vehicles.firstOrNull;
    return vehicle == null ? null : watchView(vehicle);
  }

  VehicleView watchView(Vehicle vehicle) => VehicleView(
    vehicle: vehicle,
    allFills: watch<CollectionCubit<FillUp>>().items,
    allExpenses: watch<CollectionCubit<Expense>>().items,
    allTasks: watch<CollectionCubit<ServiceTask>>().items,
    allRecords: watch<CollectionCubit<ServiceRecord>>().items,
    allTrips: watch<CollectionCubit<Trip>>().items,
    allDocuments: watch<CollectionCubit<VehicleDocument>>().items,
    now: DateTime.now(),
  );
}
