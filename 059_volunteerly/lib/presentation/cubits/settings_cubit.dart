import 'dart:convert';

import 'package:volunteerly/core/core.dart';

import '../../domain/matching.dart';

class VolunteerSettings extends Equatable {
  const VolunteerSettings({
    this.yearGoal = 40,
    this.shareWithCrew = true,
    this.crewNews = true,
    this.defaultSort = OpportunitySort.match,
    this.readNotices = const {},
  });

  factory VolunteerSettings.fromJson(Json j) => VolunteerSettings(
    yearGoal: (j['yearGoal'] as num? ?? 40).toInt(),
    shareWithCrew: j['shareWithCrew'] as bool? ?? true,
    crewNews: j['crewNews'] as bool? ?? true,
    defaultSort:
        OpportunitySort.values.asNameMap()[j['defaultSort']] ??
        OpportunitySort.match,
    readNotices: {...(j['readNotices'] as List<dynamic>? ?? []).cast<String>()},
  );

  /// Hours to give this calendar year.
  final int yearGoal;

  /// Posts finished shifts to the crew.
  final bool shareWithCrew;

  /// Lists crew updates in the inbox.
  final bool crewNews;
  final OpportunitySort defaultSort;
  final Set<String> readNotices;

  Json toJson() => {
    'yearGoal': yearGoal,
    'shareWithCrew': shareWithCrew,
    'crewNews': crewNews,
    'defaultSort': defaultSort.name,
    'readNotices': readNotices.toList(),
  };

  VolunteerSettings copyWith({
    int? yearGoal,
    bool? shareWithCrew,
    bool? crewNews,
    OpportunitySort? defaultSort,
    Set<String>? readNotices,
  }) => VolunteerSettings(
    yearGoal: yearGoal ?? this.yearGoal,
    shareWithCrew: shareWithCrew ?? this.shareWithCrew,
    crewNews: crewNews ?? this.crewNews,
    defaultSort: defaultSort ?? this.defaultSort,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    yearGoal,
    shareWithCrew,
    crewNews,
    defaultSort,
    readNotices,
  ];
}

/// Product preferences, stored on the device.
class SettingsCubit extends Cubit<VolunteerSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.settings';

  static VolunteerSettings _restore(AppServices s) {
    final stored = s.preferences.getString(_key(s));
    return stored == null
        ? const VolunteerSettings()
        : VolunteerSettings.fromJson(jsonDecode(stored) as Json);
  }

  void save(VolunteerSettings next) {
    _services.preferences.setString(_key(_services), jsonEncode(next.toJson()));
    emit(next);
  }

  void markRead(Iterable<String> ids) =>
      save(state.copyWith(readNotices: {...state.readNotices, ...ids}));
}
