import 'package:fleetview/core/core.dart';

import 'driver.dart';
import 'trip.dart';
import 'vehicle.dart';
import 'workshop.dart';

enum Permission { dispatch, repair, manageFleet, approveCosts, coach }

enum Role {
  dispatcher('Dispatcher', 'Plans trips and records fuel', {
    Permission.dispatch,
  }),
  mechanic('Mechanic', 'Checks vehicles and runs work orders', {
    Permission.repair,
  }),
  manager('Fleet manager', 'Everything, including approvals and master data', {
    ...Permission.values,
  });

  const Role(this.label, this.summary, this._permissions);

  final String label;
  final String summary;
  final Set<Permission> _permissions;

  bool can(Permission permission) => _permissions.contains(permission);
}

/// Who changed what. Never edited or deleted by the app.
class AuditEntry extends Entity {
  const AuditEntry({
    required this.id,
    required this.at,
    required this.actor,
    required this.text,
    this.vehicleId = '',
  });

  @override
  final String id;
  final DateTime at;
  final String actor;
  final String text;
  final String vehicleId;

  @override
  List<Object?> get props => [id, at, actor, text, vehicleId];
}

enum AlertKind {
  late(Icons.running_with_errors_rounded, Color(0xFFDC2626)),
  service(Icons.build_rounded, Color(0xFFD97706)),
  paper(Icons.description_outlined, Color(0xFF7C3AED)),
  fuel(Icons.local_gas_station_rounded, Color(0xFFEA580C)),
  approval(Icons.fact_check_outlined, Color(0xFF0284C7)),
  safety(Icons.health_and_safety_outlined, Color(0xFFBE185D));

  const AlertKind(this.icon, this.color);

  final IconData icon;
  final Color color;
}

class FleetAlert extends Equatable {
  const FleetAlert(
    this.kind,
    this.targetId,
    this.title,
    this.body, {
    this.urgent = false,
  });

  final AlertKind kind;

  /// Trip, vehicle, work order or driver, depending on [kind].
  final String targetId;
  final String title;
  final String body;
  final bool urgent;

  String get id => '${kind.name}-$targetId-$title';

  @override
  List<Object?> get props => [id];
}

/// Open problems across the fleet, urgent ones first.
List<FleetAlert> fleetAlerts({
  required List<Vehicle> vehicles,
  required List<Driver> drivers,
  required List<Trip> trips,
  required List<WorkOrder> orders,
  required List<SafetyEvent> safety,
  required int approvalCents,
  required DateTime now,
}) {
  String days(DateTime d) {
    final n = d.dateOnly.difference(now.dateOnly).inDays;
    return n < 0
        ? 'expired ${-n} days ago'
        : n == 0
        ? 'expires today'
        : 'expires in $n days';
  }

  final names = {for (final v in vehicles) v.id: v.name};
  final alerts = [
    for (final t in trips)
      if (t.isLate(now))
        FleetAlert(
          AlertKind.late,
          t.id,
          t.status == TripStatus.planned
              ? 'Trip ${t.id} has not left'
              : 'Trip ${t.id} is not confirmed',
          '${names[t.vehicleId] ?? 'Vehicle'} was due '
          '${Fmt.time(t.status == TripStatus.planned ? t.departAt : t.arriveAt)}',
          urgent: true,
        ),
    for (final v in vehicles) ...[
      if (v.serviceLevel(now) != DueLevel.fine &&
          !orders.any((o) => o.vehicleId == v.id && o.isService && o.isOpen))
        FleetAlert(
          AlertKind.service,
          v.id,
          '${v.name} needs a service',
          v.kmToService < 0
              ? '${Fmt.number(-v.kmToService)} km overdue'
              : '${Fmt.number(v.kmToService)} km or '
                    '${v.daysToService(now)} days left',
          urgent: v.serviceLevel(now) == DueLevel.overdue,
        ),
      for (final MapEntry(:key, :value) in v.papers.entries)
        if (expiryLevel(value, now) != DueLevel.fine)
          FleetAlert(
            AlertKind.paper,
            v.id,
            '${v.name}: ${key.label.toLowerCase()}',
            days(value),
            urgent: expiryLevel(value, now) == DueLevel.overdue,
          ),
      if (v.fuel < 0.15)
        FleetAlert(
          AlertKind.fuel,
          v.id,
          '${v.name} is low on fuel',
          '${Fmt.percent(v.fuel)} left',
        ),
    ],
    for (final o in orders)
      if (o.needsApproval(approvalCents))
        FleetAlert(
          AlertKind.approval,
          o.id,
          'Order ${o.id} waits for approval',
          '${names[o.vehicleId] ?? 'Vehicle'}: ${o.title}',
        ),
    for (final d in drivers) ...[
      if (expiryLevel(d.licenceUntil, now) != DueLevel.fine)
        FleetAlert(
          AlertKind.safety,
          d.id,
          'Licence of ${d.name}',
          days(d.licenceUntil),
          urgent: expiryLevel(d.licenceUntil, now) == DueLevel.overdue,
        ),
      if (safetyScore(d.id, safety, now) < 80)
        FleetAlert(
          AlertKind.safety,
          d.id,
          '${d.name} needs coaching',
          'Safety score ${safetyScore(d.id, safety, now)}',
        ),
    ],
  ];
  return [...alerts.where((a) => a.urgent), ...alerts.where((a) => !a.urgent)];
}
