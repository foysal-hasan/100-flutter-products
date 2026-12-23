import 'package:fleetview/core/core.dart';

class Driver extends Entity {
  const Driver({
    required this.id,
    required this.name,
    required this.phone,
    required this.licences,
    required this.licenceUntil,
    this.onLeave = false,
  });

  @override
  final String id;
  final String name;
  final String phone;

  /// Licence classes, for example B and C.
  final Set<String> licences;
  final DateTime licenceUntil;
  final bool onLeave;

  Driver copyWith({bool? onLeave}) => Driver(
    id: id,
    name: name,
    phone: phone,
    licences: licences,
    licenceUntil: licenceUntil,
    onLeave: onLeave ?? this.onLeave,
  );

  @override
  List<Object?> get props => [id, name, phone, licences, licenceUntil, onLeave];
}

enum SafetyKind {
  speeding('Speeding', 6, Icons.speed_rounded),
  braking('Harsh braking', 3, Icons.front_hand_outlined),
  cornering('Fast cornering', 3, Icons.turn_right_rounded),
  phone('Phone in hand', 10, Icons.phone_android_rounded);

  const SafetyKind(this.label, this.points, this.icon);

  final String label;

  /// Taken off the driver's score.
  final int points;
  final IconData icon;
}

class SafetyEvent extends Entity {
  const SafetyEvent({
    required this.id,
    required this.driverId,
    required this.vehicleId,
    required this.kind,
    required this.at,
    this.coached = false,
  });

  @override
  final String id;
  final String driverId;
  final String vehicleId;
  final SafetyKind kind;
  final DateTime at;

  /// Discussed with the driver; halves the penalty.
  final bool coached;

  SafetyEvent asCoached() => SafetyEvent(
    id: id,
    driverId: driverId,
    vehicleId: vehicleId,
    kind: kind,
    at: at,
    coached: true,
  );

  @override
  List<Object?> get props => [id, driverId, vehicleId, kind, at, coached];
}

/// 100 minus the points of the last 30 days, never below 0.
int safetyScore(String driverId, List<SafetyEvent> events, DateTime now) {
  final lost = events
      .where((e) => e.driverId == driverId && now.difference(e.at).inDays < 30)
      .fold<double>(
        0,
        (sum, e) => sum + (e.coached ? e.kind.points / 2 : e.kind.points),
      );
  return (100 - lost).clamp(0, 100).round();
}
