import 'package:tablevine/core/core.dart';

class DiningPreferences extends Equatable {
  const DiningPreferences({
    this.party = 2,
    this.arrivalHour = 19,
    this.preferOutdoor = false,
    this.reminderHours = 24,
    this.needs = const [],
    this.readActivity = const {},
  });

  /// Searches start with this party size and time.
  final int party;
  final int arrivalHour;

  /// Preselects a terrace when one is free.
  final bool preferOutdoor;
  final int reminderHours;

  /// The user's own dietary needs, sent with every booking.
  final List<String> needs;
  final Set<String> readActivity;

  DiningPreferences copyWith({
    int? party,
    int? arrivalHour,
    bool? preferOutdoor,
    int? reminderHours,
    List<String>? needs,
    Set<String>? readActivity,
  }) => DiningPreferences(
    party: party ?? this.party,
    arrivalHour: arrivalHour ?? this.arrivalHour,
    preferOutdoor: preferOutdoor ?? this.preferOutdoor,
    reminderHours: reminderHours ?? this.reminderHours,
    needs: needs ?? this.needs,
    readActivity: readActivity ?? this.readActivity,
  );

  @override
  List<Object?> get props => [
    party,
    arrivalHour,
    preferOutdoor,
    reminderHours,
    needs,
    readActivity,
  ];
}

/// Dining preferences persisted on the device.
class PreferencesCubit extends Cubit<DiningPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static const reminderChoices = [3, 12, 24, 48];
  static const arrivalChoices = [12, 13, 18, 19, 20, 21];

  String _key(String name) => '${_services.namespace}.prefs.$name';

  static DiningPreferences _restore(AppServices services) {
    final store = services.preferences;
    final prefix = '${services.namespace}.prefs.';
    const fallback = DiningPreferences();
    return DiningPreferences(
      party: store.getInt('${prefix}party') ?? fallback.party,
      arrivalHour: store.getInt('${prefix}arrival') ?? fallback.arrivalHour,
      preferOutdoor:
          store.getBool('${prefix}outdoor') ?? fallback.preferOutdoor,
      reminderHours:
          store.getInt('${prefix}reminder') ?? fallback.reminderHours,
      needs: store.getStringList('${prefix}needs') ?? fallback.needs,
      readActivity: {...?store.getStringList('${prefix}read')},
    );
  }

  void setParty(int value) {
    _services.preferences.setInt(_key('party'), value);
    emit(state.copyWith(party: value));
  }

  void setArrivalHour(int value) {
    _services.preferences.setInt(_key('arrival'), value);
    emit(state.copyWith(arrivalHour: value));
  }

  void setPreferOutdoor(bool value) {
    _services.preferences.setBool(_key('outdoor'), value);
    emit(state.copyWith(preferOutdoor: value));
  }

  void setReminderHours(int value) {
    _services.preferences.setInt(_key('reminder'), value);
    emit(state.copyWith(reminderHours: value));
  }

  void toggleNeed(String need) {
    final next = state.needs.contains(need)
        ? state.needs.where((n) => n != need).toList()
        : [...state.needs, need];
    _services.preferences.setStringList(_key('needs'), next);
    emit(state.copyWith(needs: next));
  }

  void markRead(Iterable<String> ids) {
    final next = {...state.readActivity, ...ids};
    if (next.length == state.readActivity.length) return;
    _services.preferences.setStringList(_key('read'), next.toList());
    emit(state.copyWith(readActivity: next));
  }
}
