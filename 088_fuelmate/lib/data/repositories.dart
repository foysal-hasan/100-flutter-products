import 'package:fuelmate/core/core.dart';

import '../domain/costs.dart';
import '../domain/fuel.dart';
import '../domain/service.dart';
import '../domain/trip.dart';
import '../domain/vehicle.dart';
import 'mappers.dart';

/// Repositories for every collection the app stores.
abstract final class Repositories {
  static RestRepository<Vehicle> vehicles(ApiClient api) => RestRepository(
    api: api,
    path: '/vehicles',
    fromJson: vehicleFromJson,
    toJson: vehicleToJson,
  );

  static RestRepository<FillUp> fillUps(ApiClient api) => RestRepository(
    api: api,
    path: '/fillups',
    fromJson: fillUpFromJson,
    toJson: fillUpToJson,
  );

  static RestRepository<Expense> expenses(ApiClient api) => RestRepository(
    api: api,
    path: '/expenses',
    fromJson: expenseFromJson,
    toJson: expenseToJson,
  );

  static RestRepository<ServiceTask> tasks(ApiClient api) => RestRepository(
    api: api,
    path: '/service_tasks',
    fromJson: taskFromJson,
    toJson: taskToJson,
  );

  static RestRepository<ServiceRecord> records(ApiClient api) => RestRepository(
    api: api,
    path: '/service_records',
    fromJson: recordFromJson,
    toJson: recordToJson,
  );

  static RestRepository<Trip> trips(ApiClient api) => RestRepository(
    api: api,
    path: '/trips',
    fromJson: tripFromJson,
    toJson: tripToJson,
  );

  static RestRepository<VehicleDocument> documents(ApiClient api) =>
      RestRepository(
        api: api,
        path: '/documents',
        fromJson: documentFromJson,
        toJson: documentToJson,
      );
}
