import 'dart:convert';

import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';

/// Persisted cinema-going preferences.
class ViewerPrefs extends Equatable {
  const ViewerPrefs({
    this.homeCinemaId = 'c1',
    this.seats = SeatPreference.middle,
    this.reminderHours = 48,
    this.hideSpoilers = true,
    this.dismissed = const {},
  });

  factory ViewerPrefs.fromJson(Json json) => ViewerPrefs(
    homeCinemaId: json['homeCinemaId'] as String,
    seats: SeatPreference.values.byName(json['seats'] as String),
    reminderHours: (json['reminderHours'] as num).toInt(),
    hideSpoilers: json['hideSpoilers'] as bool,
    dismissed: (json['dismissed'] as List<dynamic>).cast<String>().toSet(),
  );

  /// Selected first when choosing a showtime.
  final String homeCinemaId;

  /// Zone used by "Pick best seats".
  final SeatPreference seats;
  final int reminderHours;

  /// Blurs reviews flagged as containing spoilers.
  final bool hideSpoilers;

  /// Identifiers of alerts the user cleared.
  final Set<String> dismissed;

  Json toJson() => {
    'homeCinemaId': homeCinemaId,
    'seats': seats.name,
    'reminderHours': reminderHours,
    'hideSpoilers': hideSpoilers,
    'dismissed': dismissed.toList(),
  };

  ViewerPrefs copyWith({
    String? homeCinemaId,
    SeatPreference? seats,
    int? reminderHours,
    bool? hideSpoilers,
    Set<String>? dismissed,
  }) => ViewerPrefs(
    homeCinemaId: homeCinemaId ?? this.homeCinemaId,
    seats: seats ?? this.seats,
    reminderHours: reminderHours ?? this.reminderHours,
    hideSpoilers: hideSpoilers ?? this.hideSpoilers,
    dismissed: dismissed ?? this.dismissed,
  );

  @override
  List<Object?> get props => [
    homeCinemaId,
    seats,
    reminderHours,
    hideSpoilers,
    dismissed,
  ];
}

class ViewerPrefsCubit extends Cubit<ViewerPrefs> {
  ViewerPrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.viewerPrefs';

  static ViewerPrefs _restore(AppServices services) {
    final stored = services.preferences.getString(_key(services));
    return stored == null
        ? const ViewerPrefs()
        : ViewerPrefs.fromJson(jsonDecode(stored) as Json);
  }

  void save(ViewerPrefs prefs) {
    emit(prefs);
    _services.preferences.setString(
      _key(_services),
      jsonEncode(prefs.toJson()),
    );
  }

  void dismiss(Iterable<String> alerts) =>
      save(state.copyWith(dismissed: {...state.dismissed, ...alerts}));

  void restore(String alert) =>
      save(state.copyWith(dismissed: {...state.dismissed}..remove(alert)));
}
