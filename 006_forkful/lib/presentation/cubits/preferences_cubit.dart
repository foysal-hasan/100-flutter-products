import 'package:forkful/core/core.dart';

import '../../domain/restaurant.dart';

class AppPreferences extends Equatable {
  const AppPreferences({
    this.tipPercent = 10,
    this.diet,
    this.contactless = false,
    this.cutlery = false,
    this.recentSearches = const [],
    this.readActivity = const {},
  });

  /// Preselected rider tip at checkout.
  final int tipPercent;

  /// Dims dishes that do not suit this diet.
  final Diet? diet;
  final bool contactless;
  final bool cutlery;
  final List<String> recentSearches;
  final Set<String> readActivity;

  AppPreferences copyWith({
    int? tipPercent,
    Diet? Function()? diet,
    bool? contactless,
    bool? cutlery,
    List<String>? recentSearches,
    Set<String>? readActivity,
  }) => AppPreferences(
    tipPercent: tipPercent ?? this.tipPercent,
    diet: diet == null ? this.diet : diet(),
    contactless: contactless ?? this.contactless,
    cutlery: cutlery ?? this.cutlery,
    recentSearches: recentSearches ?? this.recentSearches,
    readActivity: readActivity ?? this.readActivity,
  );

  @override
  List<Object?> get props => [
    tipPercent,
    diet,
    contactless,
    cutlery,
    recentSearches,
    readActivity,
  ];
}

/// Product preferences persisted on the device.
class PreferencesCubit extends Cubit<AppPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static const tipChoices = [0, 5, 10, 15, 20];
  static const _maxRecent = 6;

  String _key(String name) => '${_services.namespace}.prefs.$name';

  static AppPreferences _restore(AppServices services) {
    final store = services.preferences;
    final prefix = '${services.namespace}.prefs.';
    return AppPreferences(
      tipPercent: store.getInt('${prefix}tip') ?? 10,
      diet: Diet.values.asNameMap()[store.getString('${prefix}diet')],
      contactless: store.getBool('${prefix}contactless') ?? false,
      cutlery: store.getBool('${prefix}cutlery') ?? false,
      recentSearches: store.getStringList('${prefix}recent') ?? const [],
      readActivity: {...?store.getStringList('${prefix}read')},
    );
  }

  void setTip(int percent) {
    _services.preferences.setInt(_key('tip'), percent);
    emit(state.copyWith(tipPercent: percent));
  }

  void setDiet(Diet? diet) {
    diet == null
        ? _services.preferences.remove(_key('diet'))
        : _services.preferences.setString(_key('diet'), diet.name);
    emit(state.copyWith(diet: () => diet));
  }

  void setContactless(bool value) {
    _services.preferences.setBool(_key('contactless'), value);
    emit(state.copyWith(contactless: value));
  }

  void setCutlery(bool value) {
    _services.preferences.setBool(_key('cutlery'), value);
    emit(state.copyWith(cutlery: value));
  }

  void remember(String query) {
    final term = query.trim();
    if (term.length < 2) return;
    _setRecent(
      [
        term,
        ...state.recentSearches.where(
          (q) => q.toLowerCase() != term.toLowerCase(),
        ),
      ].take(_maxRecent).toList(),
    );
  }

  void clearRecent() => _setRecent(const []);

  void _setRecent(List<String> searches) {
    _services.preferences.setStringList(_key('recent'), searches);
    emit(state.copyWith(recentSearches: searches));
  }

  void markRead(Iterable<String> ids) {
    final next = {...state.readActivity, ...ids};
    if (next.length == state.readActivity.length) return;
    _services.preferences.setStringList(_key('read'), next.toList());
    emit(state.copyWith(readActivity: next));
  }
}
