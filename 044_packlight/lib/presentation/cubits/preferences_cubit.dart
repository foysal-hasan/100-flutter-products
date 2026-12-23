import 'package:packlight/core/core.dart';

import '../../domain/weight.dart';

class PackPreferences extends Equatable {
  const PackPreferences({
    this.unit = WeightUnit.metric,
    this.laundryEvery = 7,
    this.leadDays = 7,
    this.groupByBag = false,
    this.dismissed = const {},
  });

  final WeightUnit unit;

  /// Days of clothes in generated lists.
  final int laundryEvery;

  /// How early packing reminders begin.
  final int leadDays;

  /// Groups trip lists by bag instead of category.
  final bool groupByBag;

  /// Reminders the user waved off.
  final Set<String> dismissed;

  @override
  List<Object?> get props => [
    unit,
    laundryEvery,
    leadDays,
    groupByBag,
    dismissed,
  ];
}

class PreferencesCubit extends Cubit<PackPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static PackPreferences _restore(AppServices services) {
    final p = services.preferences;
    final n = services.namespace;
    return PackPreferences(
      unit:
          WeightUnit.values.asNameMap()[p.getString('$n.unit')] ??
          WeightUnit.metric,
      laundryEvery: p.getInt('$n.laundryEvery') ?? 7,
      leadDays: p.getInt('$n.leadDays') ?? 7,
      groupByBag: p.getBool('$n.groupByBag') ?? false,
      dismissed: {...?p.getStringList('$n.dismissed')},
    );
  }

  String _key(String name) => '${_services.namespace}.$name';

  void setUnit(WeightUnit unit) {
    _services.preferences.setString(_key('unit'), unit.name);
    emit(_restore(_services));
  }

  void setLaundryEvery(int days) {
    _services.preferences.setInt(_key('laundryEvery'), days);
    emit(_restore(_services));
  }

  void setLeadDays(int days) {
    _services.preferences.setInt(_key('leadDays'), days);
    emit(_restore(_services));
  }

  void setGroupByBag(bool value) {
    _services.preferences.setBool(_key('groupByBag'), value);
    emit(_restore(_services));
  }

  void dismiss(String reminderId) {
    _services.preferences.setStringList(_key('dismissed'), [
      ...state.dismissed,
      reminderId,
    ]);
    emit(_restore(_services));
  }

  void restore(String reminderId) {
    _services.preferences.setStringList(
      _key('dismissed'),
      state.dismissed.where((id) => id != reminderId).toList(),
    );
    emit(_restore(_services));
  }
}
