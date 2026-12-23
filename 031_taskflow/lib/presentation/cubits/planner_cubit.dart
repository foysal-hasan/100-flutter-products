import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';

/// Planning preferences and read notifications.
class PlannerSettings extends Equatable {
  const PlannerSettings({
    this.capacity = 300,
    this.goal = 2,
    this.weekStartsMonday = true,
    this.newTasksToday = true,
    this.mutedKinds = const {},
    this.readAlerts = const {},
  });

  /// Minutes of planned work per day before a day counts as overbooked.
  final int capacity;

  /// Tasks per day that keep the streak alive.
  final int goal;
  final bool weekStartsMonday;

  /// Whether new tasks default to today or to no date.
  final bool newTasksToday;
  final Set<AlertKind> mutedKinds;
  final Set<String> readAlerts;

  PlannerSettings copyWith({
    int? capacity,
    int? goal,
    bool? weekStartsMonday,
    bool? newTasksToday,
    Set<AlertKind>? mutedKinds,
    Set<String>? readAlerts,
  }) => PlannerSettings(
    capacity: capacity ?? this.capacity,
    goal: goal ?? this.goal,
    weekStartsMonday: weekStartsMonday ?? this.weekStartsMonday,
    newTasksToday: newTasksToday ?? this.newTasksToday,
    mutedKinds: mutedKinds ?? this.mutedKinds,
    readAlerts: readAlerts ?? this.readAlerts,
  );

  @override
  List<Object?> get props => [
    capacity,
    goal,
    weekStartsMonday,
    newTasksToday,
    mutedKinds,
    readAlerts,
  ];
}

class PlannerCubit extends Cubit<PlannerSettings> {
  PlannerCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static PlannerSettings _restore(AppServices s) {
    final p = s.preferences;
    String key(String name) => '${s.namespace}.planner.$name';
    const defaults = PlannerSettings();
    final kinds = AlertKind.values.asNameMap();
    return PlannerSettings(
      capacity: p.getInt(key('capacity')) ?? defaults.capacity,
      goal: p.getInt(key('goal')) ?? defaults.goal,
      weekStartsMonday: p.getBool(key('monday')) ?? defaults.weekStartsMonday,
      newTasksToday: p.getBool(key('today')) ?? defaults.newTasksToday,
      mutedKinds: {
        for (final name in p.getStringList(key('muted')) ?? const <String>[])
          ?kinds[name],
      },
      readAlerts: {...?p.getStringList(key('read'))},
    );
  }

  Future<void> save(PlannerSettings next) async {
    emit(next);
    final p = _services.preferences;
    String key(String name) => '${_services.namespace}.planner.$name';
    await p.setInt(key('capacity'), next.capacity);
    await p.setInt(key('goal'), next.goal);
    await p.setBool(key('monday'), next.weekStartsMonday);
    await p.setBool(key('today'), next.newTasksToday);
    await p.setStringList(key('muted'), [
      for (final kind in next.mutedKinds) kind.name,
    ]);
    await p.setStringList(key('read'), next.readAlerts.toList());
  }

  void toggleAlerts(AlertKind kind, {required bool enabled}) => save(
    state.copyWith(
      mutedKinds: enabled
          ? ({...state.mutedKinds}..remove(kind))
          : {...state.mutedKinds, kind},
    ),
  );

  /// Marks [ids] as read and forgets ids that no longer exist in [current].
  void markRead(Iterable<String> ids, Iterable<PlannerAlert> current) {
    final known = {for (final alert in current) alert.id};
    save(
      state.copyWith(
        readAlerts: {...state.readAlerts, ...ids}.intersection(known),
      ),
    );
  }
}
