import 'dart:convert';

import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/city.dart';
import '../../domain/person.dart';

class Prefs extends Equatable {
  const Prefs({
    this.use24Hour = true,
    this.showSeconds = true,
    this.homeCityId,
    this.workStart = 9 * 60,
    this.workEnd = 17 * 60,
    this.weekStartsSunday = false,
    this.snoozeMinutes = 9,
    this.readNotices = const {},
  });

  factory Prefs.fromJson(Json json) => Prefs(
    use24Hour: json['use24Hour'] as bool,
    showSeconds: json['showSeconds'] as bool,
    homeCityId: json['homeCityId'] as String?,
    workStart: (json['workStart'] as num).toInt(),
    workEnd: (json['workEnd'] as num).toInt(),
    weekStartsSunday: json['weekStartsSunday'] as bool,
    snoozeMinutes: (json['snoozeMinutes'] as num).toInt(),
    readNotices: (json['readNotices'] as List<dynamic>).cast<String>().toSet(),
  );

  final bool use24Hour;
  final bool showSeconds;

  /// Null follows the device time zone.
  final String? homeCityId;
  final int workStart;
  final int workEnd;
  final bool weekStartsSunday;
  final int snoozeMinutes;
  final Set<String> readNotices;

  City get home => homeCityId == null
      ? cityForDevice(DateTime.now())
      : catalogCity(homeCityId!);

  /// The user as a meeting attendee.
  Person get self => Person(
    id: 'self',
    name: 'You',
    role: 'Organiser',
    cityId: home.id,
    workStart: workStart,
    workEnd: workEnd,
  );

  List<int> get weekdayOrder => [
    if (weekStartsSunday) 7,
    1,
    2,
    3,
    4,
    5,
    6,
  ].followedBy([if (!weekStartsSunday) 7]).toList();

  /// Formats a wall-clock time in the preferred style.
  String clock(DateTime wall, {bool seconds = false}) => Fmt.pattern(
    '${use24Hour ? 'HH' : 'h'}:mm${seconds ? ':ss' : ''}${use24Hour ? '' : ' a'}',
    wall,
  );

  /// Formats minutes after midnight.
  String minuteOfDay(int minutes) =>
      clock(DateTime.utc(2026, 1, 1, minutes ~/ 60, minutes % 60));

  Json toJson() => {
    'use24Hour': use24Hour,
    'showSeconds': showSeconds,
    'homeCityId': homeCityId,
    'workStart': workStart,
    'workEnd': workEnd,
    'weekStartsSunday': weekStartsSunday,
    'snoozeMinutes': snoozeMinutes,
    'readNotices': readNotices.toList(),
  };

  Prefs copyWith({
    bool? use24Hour,
    bool? showSeconds,
    String? Function()? homeCityId,
    int? workStart,
    int? workEnd,
    bool? weekStartsSunday,
    int? snoozeMinutes,
    Set<String>? readNotices,
  }) => Prefs(
    use24Hour: use24Hour ?? this.use24Hour,
    showSeconds: showSeconds ?? this.showSeconds,
    homeCityId: homeCityId == null ? this.homeCityId : homeCityId(),
    workStart: workStart ?? this.workStart,
    workEnd: workEnd ?? this.workEnd,
    weekStartsSunday: weekStartsSunday ?? this.weekStartsSunday,
    snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    use24Hour,
    showSeconds,
    homeCityId,
    workStart,
    workEnd,
    weekStartsSunday,
    snoozeMinutes,
    readNotices,
  ];
}

/// Persisted product preferences.
class PrefsCubit extends Cubit<Prefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Prefs _restore(AppServices services) {
    final stored = services.preferences.getString(
      '${services.namespace}.prefs',
    );
    return stored == null
        ? const Prefs()
        : Prefs.fromJson(jsonDecode(stored) as Json);
  }

  void save(Prefs prefs) {
    emit(prefs);
    _services.preferences.setString(
      '${_services.namespace}.prefs',
      jsonEncode(prefs.toJson()),
    );
  }

  void markRead(Iterable<String> ids) =>
      save(state.copyWith(readNotices: {...state.readNotices, ...ids}));
}

extension PrefsContext on BuildContext {
  /// Rebuilds the caller when preferences change.
  Prefs get prefs => watch<PrefsCubit>().state;
}
