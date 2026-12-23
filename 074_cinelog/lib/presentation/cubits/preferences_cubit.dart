import 'package:cinelog/core/core.dart';

import '../../domain/viewing.dart';

class CinemaPreferences extends Equatable {
  const CinemaPreferences({
    this.yearlyGoal = 25,
    this.services = const {'Lantern'},
    this.hideSpoilers = true,
    this.weekStartsOnMonday = true,
    this.usualVenue = Venue.home,
    this.activitySeenAt,
  });

  final int yearlyGoal;

  /// Streaming services the user subscribes to.
  final Set<String> services;
  final bool hideSpoilers;
  final bool weekStartsOnMonday;

  /// Preselected when logging a film.
  final Venue usualVenue;
  final DateTime? activitySeenAt;

  CinemaPreferences copyWith({
    int? yearlyGoal,
    Set<String>? services,
    bool? hideSpoilers,
    bool? weekStartsOnMonday,
    Venue? usualVenue,
    DateTime? activitySeenAt,
  }) => CinemaPreferences(
    yearlyGoal: yearlyGoal ?? this.yearlyGoal,
    services: services ?? this.services,
    hideSpoilers: hideSpoilers ?? this.hideSpoilers,
    weekStartsOnMonday: weekStartsOnMonday ?? this.weekStartsOnMonday,
    usualVenue: usualVenue ?? this.usualVenue,
    activitySeenAt: activitySeenAt ?? this.activitySeenAt,
  );

  @override
  List<Object?> get props => [
    yearlyGoal,
    services,
    hideSpoilers,
    weekStartsOnMonday,
    usualVenue,
    activitySeenAt,
  ];
}

/// Persisted goal, service and display preferences.
class PreferencesCubit extends Cubit<CinemaPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static CinemaPreferences _restore(AppServices s) {
    final p = s.preferences;
    String key(String name) => '${s.namespace}.$name';
    const d = CinemaPreferences();
    final seen = p.getString(key('activitySeenAt'));
    return CinemaPreferences(
      yearlyGoal: p.getInt(key('goal')) ?? d.yearlyGoal,
      services: p.getStringList(key('services'))?.toSet() ?? d.services,
      hideSpoilers: p.getBool(key('hideSpoilers')) ?? d.hideSpoilers,
      weekStartsOnMonday: p.getBool(key('monday')) ?? d.weekStartsOnMonday,
      usualVenue:
          Venue.values.asNameMap()[p.getString(key('venue'))] ?? d.usualVenue,
      activitySeenAt: seen == null ? null : DateTime.parse(seen),
    );
  }

  void save(CinemaPreferences next) {
    emit(next);
    String key(String name) => '${_services.namespace}.$name';
    final p = _services.preferences
      ..setInt(key('goal'), next.yearlyGoal)
      ..setStringList(key('services'), next.services.toList())
      ..setBool(key('hideSpoilers'), next.hideSpoilers)
      ..setBool(key('monday'), next.weekStartsOnMonday)
      ..setString(key('venue'), next.usualVenue.name);
    if (next.activitySeenAt case final at?) {
      p.setString(key('activitySeenAt'), at.toIso8601String());
    }
  }

  void markActivitySeen() =>
      save(state.copyWith(activitySeenAt: DateTime.now()));
}
