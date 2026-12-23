import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';

class FleetPrefs extends Equatable {
  const FleetPrefs({
    this.role = Role.manager,
    this.miles = false,
    this.approvalCents = 50000,
    this.maxDrivingHours = 9,
    this.seenAlerts = const {},
  });

  final Role role;
  final bool miles;

  /// Work orders above this need a manager's approval.
  final int approvalCents;
  final int maxDrivingHours;
  final Set<String> seenAlerts;

  FleetPrefs copyWith({
    Role? role,
    bool? miles,
    int? approvalCents,
    int? maxDrivingHours,
    Set<String>? seenAlerts,
  }) => FleetPrefs(
    role: role ?? this.role,
    miles: miles ?? this.miles,
    approvalCents: approvalCents ?? this.approvalCents,
    maxDrivingHours: maxDrivingHours ?? this.maxDrivingHours,
    seenAlerts: seenAlerts ?? this.seenAlerts,
  );

  @override
  List<Object?> get props => [
    role,
    miles,
    approvalCents,
    maxDrivingHours,
    seenAlerts,
  ];
}

class PrefsCubit extends Cubit<FleetPrefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static FleetPrefs _restore(AppServices s) {
    final p = s.preferences;
    final k = '${s.namespace}.prefs';
    const fallback = FleetPrefs();
    return FleetPrefs(
      role: Role.values.asNameMap()[p.getString('$k.role')] ?? fallback.role,
      miles: p.getBool('$k.miles') ?? fallback.miles,
      approvalCents: p.getInt('$k.approvalCents') ?? fallback.approvalCents,
      maxDrivingHours:
          p.getInt('$k.maxDrivingHours') ?? fallback.maxDrivingHours,
      seenAlerts: {...?p.getStringList('$k.seenAlerts')},
    );
  }

  void save(FleetPrefs next) {
    final k = '${_services.namespace}.prefs';
    _services.preferences
      ..setString('$k.role', next.role.name)
      ..setBool('$k.miles', next.miles)
      ..setInt('$k.approvalCents', next.approvalCents)
      ..setInt('$k.maxDrivingHours', next.maxDrivingHours)
      ..setStringList('$k.seenAlerts', next.seenAlerts.toList());
    emit(next);
  }

  void markSeen(Iterable<String> ids) =>
      save(state.copyWith(seenAlerts: {...state.seenAlerts, ...ids}));
}
