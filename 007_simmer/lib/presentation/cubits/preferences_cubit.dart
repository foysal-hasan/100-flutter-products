import 'package:simmer/core/core.dart';

import '../../domain/measure.dart';

class KitchenPreferences extends Equatable {
  const KitchenPreferences({
    this.system = MeasureSystem.metric,
    this.firstWeekday = DateTime.monday,
    this.servings = 2,
    this.weeklyGoal = 4,
    this.staples = defaultStaples,
    this.onHand = const {},
  });

  static const defaultStaples = {
    'Olive oil',
    'Black pepper',
    'Sea salt',
    'Sugar',
    'Plain flour',
    'Water',
  };

  final MeasureSystem system;
  final int firstWeekday;

  /// People usually cooked for; new plans start with this.
  final int servings;

  /// Cooks per week to aim for.
  final int weeklyGoal;

  /// Always in the cupboard, never put on the shopping list.
  final Set<String> staples;

  /// Ingredients ticked in "Use what I have".
  final Set<String> onHand;

  KitchenPreferences copyWith({
    MeasureSystem? system,
    int? firstWeekday,
    int? servings,
    int? weeklyGoal,
    Set<String>? staples,
    Set<String>? onHand,
  }) => KitchenPreferences(
    system: system ?? this.system,
    firstWeekday: firstWeekday ?? this.firstWeekday,
    servings: servings ?? this.servings,
    weeklyGoal: weeklyGoal ?? this.weeklyGoal,
    staples: staples ?? this.staples,
    onHand: onHand ?? this.onHand,
  );

  @override
  List<Object?> get props => [
    system,
    firstWeekday,
    servings,
    weeklyGoal,
    staples,
    onHand,
  ];
}

/// Kitchen preferences persisted on the device.
class PreferencesCubit extends Cubit<KitchenPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  String _key(String name) => '${_services.namespace}.prefs.$name';

  static KitchenPreferences _restore(AppServices services) {
    final store = services.preferences;
    final prefix = '${services.namespace}.prefs.';
    const fallback = KitchenPreferences();
    return KitchenPreferences(
      system:
          MeasureSystem.values.asNameMap()[store.getString(
            '${prefix}system',
          )] ??
          fallback.system,
      firstWeekday: store.getInt('${prefix}weekday') ?? fallback.firstWeekday,
      servings: store.getInt('${prefix}servings') ?? fallback.servings,
      weeklyGoal: store.getInt('${prefix}goal') ?? fallback.weeklyGoal,
      staples:
          store.getStringList('${prefix}staples')?.toSet() ?? fallback.staples,
      onHand: {...?store.getStringList('${prefix}onHand')},
    );
  }

  void setSystem(MeasureSystem value) {
    _services.preferences.setString(_key('system'), value.name);
    emit(state.copyWith(system: value));
  }

  void setFirstWeekday(int value) {
    _services.preferences.setInt(_key('weekday'), value);
    emit(state.copyWith(firstWeekday: value));
  }

  void setServings(int value) {
    _services.preferences.setInt(_key('servings'), value);
    emit(state.copyWith(servings: value));
  }

  void setWeeklyGoal(int value) {
    _services.preferences.setInt(_key('goal'), value);
    emit(state.copyWith(weeklyGoal: value));
  }

  void toggleStaple(String name) {
    final next = _toggled(state.staples, name);
    _services.preferences.setStringList(_key('staples'), next.toList());
    emit(state.copyWith(staples: next));
  }

  void toggleOnHand(String name) => _setOnHand(_toggled(state.onHand, name));

  void clearOnHand() => _setOnHand(const {});

  void _setOnHand(Set<String> next) {
    _services.preferences.setStringList(_key('onHand'), next.toList());
    emit(state.copyWith(onHand: next));
  }

  static Set<String> _toggled(Set<String> set, String name) =>
      set.contains(name) ? ({...set}..remove(name)) : {...set, name};
}
