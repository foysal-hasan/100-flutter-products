import 'package:fuelmate/core/core.dart';

import '../domain/costs.dart';
import '../domain/fuel.dart';
import '../domain/service.dart';
import '../domain/trip.dart';
import '../domain/vehicle.dart';

int _int(Json json, String key) => (json[key] as num).toInt();
DateTime _date(Json json, String key) => DateTime.parse(json[key] as String);

Vehicle vehicleFromJson(Json json) => Vehicle(
  id: json['id'] as String,
  name: json['name'] as String,
  plate: json['plate'] as String,
  model: json['model'] as String,
  year: _int(json, 'year'),
  startOdometer: _int(json, 'startOdometer'),
  capacity: (json['capacity'] as num).toDouble(),
  fuel: FuelType.values.byName(json['fuel'] as String),
  body: BodyStyle.values.byName(json['body'] as String),
  colorValue: _int(json, 'colorValue'),
);

Json vehicleToJson(Vehicle vehicle) => {
  'id': vehicle.id,
  'name': vehicle.name,
  'plate': vehicle.plate,
  'model': vehicle.model,
  'year': vehicle.year,
  'startOdometer': vehicle.startOdometer,
  'capacity': vehicle.capacity,
  'fuel': vehicle.fuel.name,
  'body': vehicle.body.name,
  'colorValue': vehicle.colorValue,
};

FillUp fillUpFromJson(Json json) => FillUp(
  id: json['id'] as String,
  vehicleId: json['vehicleId'] as String,
  date: _date(json, 'date'),
  odometer: _int(json, 'odometer'),
  amount: (json['amount'] as num).toDouble(),
  totalCents: _int(json, 'totalCents'),
  station: json['station'] as String,
  isFull: json['isFull'] as bool,
  missedPrevious: json['missedPrevious'] as bool,
  notes: json['notes'] as String,
);

Json fillUpToJson(FillUp fill) => {
  'id': fill.id,
  'vehicleId': fill.vehicleId,
  'date': fill.date.toIso8601String(),
  'odometer': fill.odometer,
  'amount': fill.amount,
  'totalCents': fill.totalCents,
  'station': fill.station,
  'isFull': fill.isFull,
  'missedPrevious': fill.missedPrevious,
  'notes': fill.notes,
};

Expense expenseFromJson(Json json) => Expense(
  id: json['id'] as String,
  vehicleId: json['vehicleId'] as String,
  category: CostCategory.values.byName(json['category'] as String),
  cents: _int(json, 'cents'),
  date: _date(json, 'date'),
  note: json['note'] as String,
);

Json expenseToJson(Expense expense) => {
  'id': expense.id,
  'vehicleId': expense.vehicleId,
  'category': expense.category.name,
  'cents': expense.cents,
  'date': expense.date.toIso8601String(),
  'note': expense.note,
};

ServiceTask taskFromJson(Json json) => ServiceTask(
  id: json['id'] as String,
  vehicleId: json['vehicleId'] as String,
  title: json['title'] as String,
  intervalKm: (json['intervalKm'] as num?)?.toInt(),
  intervalMonths: (json['intervalMonths'] as num?)?.toInt(),
  lastOdometer: _int(json, 'lastOdometer'),
  lastDate: _date(json, 'lastDate'),
);

Json taskToJson(ServiceTask task) => {
  'id': task.id,
  'vehicleId': task.vehicleId,
  'title': task.title,
  'intervalKm': task.intervalKm,
  'intervalMonths': task.intervalMonths,
  'lastOdometer': task.lastOdometer,
  'lastDate': task.lastDate.toIso8601String(),
};

ServiceRecord recordFromJson(Json json) => ServiceRecord(
  id: json['id'] as String,
  vehicleId: json['vehicleId'] as String,
  taskId: json['taskId'] as String?,
  title: json['title'] as String,
  date: _date(json, 'date'),
  odometer: _int(json, 'odometer'),
  cents: _int(json, 'cents'),
  workshop: json['workshop'] as String,
  notes: json['notes'] as String,
);

Json recordToJson(ServiceRecord record) => {
  'id': record.id,
  'vehicleId': record.vehicleId,
  'taskId': record.taskId,
  'title': record.title,
  'date': record.date.toIso8601String(),
  'odometer': record.odometer,
  'cents': record.cents,
  'workshop': record.workshop,
  'notes': record.notes,
};

Trip tripFromJson(Json json) => Trip(
  id: json['id'] as String,
  vehicleId: json['vehicleId'] as String,
  date: _date(json, 'date'),
  from: json['from'] as String,
  to: json['to'] as String,
  startOdometer: _int(json, 'startOdometer'),
  endOdometer: _int(json, 'endOdometer'),
  purpose: TripPurpose.values.byName(json['purpose'] as String),
  notes: json['notes'] as String,
);

Json tripToJson(Trip trip) => {
  'id': trip.id,
  'vehicleId': trip.vehicleId,
  'date': trip.date.toIso8601String(),
  'from': trip.from,
  'to': trip.to,
  'startOdometer': trip.startOdometer,
  'endOdometer': trip.endOdometer,
  'purpose': trip.purpose.name,
  'notes': trip.notes,
};

VehicleDocument documentFromJson(Json json) => VehicleDocument(
  id: json['id'] as String,
  vehicleId: json['vehicleId'] as String,
  kind: DocumentKind.values.byName(json['kind'] as String),
  number: json['number'] as String,
  issuer: json['issuer'] as String,
  expiresOn: _date(json, 'expiresOn'),
);

Json documentToJson(VehicleDocument document) => {
  'id': document.id,
  'vehicleId': document.vehicleId,
  'kind': document.kind.name,
  'number': document.number,
  'issuer': document.issuer,
  'expiresOn': document.expiresOn.toIso8601String(),
};
