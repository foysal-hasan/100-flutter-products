import 'package:pantrypal/core/core.dart';

class PantryPreferences extends Equatable {
  const PantryPreferences({
    this.soonDays = 5,
    this.currency = r'$',
    this.budget = 12000,
    this.shelfView = true,
    this.readActivity = const {},
  });

  /// Days before expiry that count as "use soon".
  final int soonDays;
  final String currency;

  /// Monthly grocery budget in cents, zero for none.
  final int budget;

  /// Drawn shelves instead of a list.
  final bool shelfView;
  final Set<String> readActivity;

  PantryPreferences copyWith({
    int? soonDays,
    String? currency,
    int? budget,
    bool? shelfView,
    Set<String>? readActivity,
  }) => PantryPreferences(
    soonDays: soonDays ?? this.soonDays,
    currency: currency ?? this.currency,
    budget: budget ?? this.budget,
    shelfView: shelfView ?? this.shelfView,
    readActivity: readActivity ?? this.readActivity,
  );

  @override
  List<Object?> get props => [
    soonDays,
    currency,
    budget,
    shelfView,
    readActivity,
  ];
}

/// Pantry preferences persisted on the device.
class PreferencesCubit extends Cubit<PantryPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static const soonChoices = [2, 3, 5, 7, 10];
  static const currencies = [r'$', '€', '£'];

  String _key(String name) => '${_services.namespace}.prefs.$name';

  static PantryPreferences _restore(AppServices services) {
    final store = services.preferences;
    final prefix = '${services.namespace}.prefs.';
    const fallback = PantryPreferences();
    return PantryPreferences(
      soonDays: store.getInt('${prefix}soon') ?? fallback.soonDays,
      currency: store.getString('${prefix}currency') ?? fallback.currency,
      budget: store.getInt('${prefix}budget') ?? fallback.budget,
      shelfView: store.getBool('${prefix}shelves') ?? fallback.shelfView,
      readActivity: {...?store.getStringList('${prefix}read')},
    );
  }

  void setSoonDays(int value) {
    _services.preferences.setInt(_key('soon'), value);
    emit(state.copyWith(soonDays: value));
  }

  void setCurrency(String value) {
    _services.preferences.setString(_key('currency'), value);
    emit(state.copyWith(currency: value));
  }

  void setBudget(int cents) {
    _services.preferences.setInt(_key('budget'), cents);
    emit(state.copyWith(budget: cents));
  }

  void setShelfView(bool value) {
    _services.preferences.setBool(_key('shelves'), value);
    emit(state.copyWith(shelfView: value));
  }

  void markRead(Iterable<String> ids) {
    final next = {...state.readActivity, ...ids};
    if (next.length == state.readActivity.length) return;
    _services.preferences.setStringList(_key('read'), next.toList());
    emit(state.copyWith(readActivity: next));
  }
}
