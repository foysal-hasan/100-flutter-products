import 'package:meetly/core/core.dart';

class MeetingPrefs extends Equatable {
  const MeetingPrefs({
    this.defaultMinutes = 45,
    this.showCost = true,
    this.hourlyCost = 60,
    this.agendaHours = 24,
    this.dueDays = 7,
  });

  /// Length of new meetings.
  final int defaultMinutes;
  final bool showCost;

  /// Average cost of one person for one hour.
  final int hourlyCost;

  /// How long before the start a missing agenda is reported.
  final int agendaHours;

  /// Default time to finish an action.
  final int dueDays;

  @override
  List<Object?> get props => [
    defaultMinutes,
    showCost,
    hourlyCost,
    agendaHours,
    dueDays,
  ];
}

/// Persisted [MeetingPrefs].
class PrefsCubit extends Cubit<MeetingPrefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static MeetingPrefs _restore(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    const base = MeetingPrefs();
    return MeetingPrefs(
      defaultMinutes: p.getInt('$n.defaultMinutes') ?? base.defaultMinutes,
      showCost: p.getBool('$n.showCost') ?? base.showCost,
      hourlyCost: p.getInt('$n.hourlyCost') ?? base.hourlyCost,
      agendaHours: p.getInt('$n.agendaHours') ?? base.agendaHours,
      dueDays: p.getInt('$n.dueDays') ?? base.dueDays,
    );
  }

  void setDefaultMinutes(int value) => _save('defaultMinutes', value);
  void setHourlyCost(int value) => _save('hourlyCost', value);
  void setAgendaHours(int value) => _save('agendaHours', value);
  void setDueDays(int value) => _save('dueDays', value);

  void setShowCost(bool value) {
    _services.preferences.setBool('${_services.namespace}.showCost', value);
    emit(_restore(_services));
  }

  void _save(String key, int value) {
    _services.preferences.setInt('${_services.namespace}.$key', value);
    emit(_restore(_services));
  }
}
