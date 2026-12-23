import 'dart:convert';

import 'package:radiogarden/core/core.dart';

/// Persisted receiver preferences.
class RadioPrefs extends Equatable {
  const RadioPrefs({
    this.lastFrequency = 94.1,
    this.playOnLaunch = false,
    this.kbps = 128,
    this.sleepMinutes = 30,
    this.aheadHours = 24,
    this.storageMegabytes = 500,
    this.dismissed = const {},
  });

  factory RadioPrefs.fromJson(Json json) => RadioPrefs(
    lastFrequency: (json['lastFrequency'] as num).toDouble(),
    playOnLaunch: json['playOnLaunch'] as bool,
    kbps: (json['kbps'] as num).toInt(),
    sleepMinutes: (json['sleepMinutes'] as num).toInt(),
    aheadHours: (json['aheadHours'] as num).toInt(),
    storageMegabytes: (json['storageMegabytes'] as num).toInt(),
    dismissed: (json['dismissed'] as List<dynamic>).cast<String>().toSet(),
  );

  /// Where the dial was left.
  final double lastFrequency;
  final bool playOnLaunch;

  /// Stream and recording quality.
  final int kbps;
  final int sleepMinutes;

  /// How early followed shows appear in the inbox.
  final int aheadHours;
  final int storageMegabytes;
  final Set<String> dismissed;

  Json toJson() => {
    'lastFrequency': lastFrequency,
    'playOnLaunch': playOnLaunch,
    'kbps': kbps,
    'sleepMinutes': sleepMinutes,
    'aheadHours': aheadHours,
    'storageMegabytes': storageMegabytes,
    'dismissed': dismissed.toList(),
  };

  RadioPrefs copyWith({
    double? lastFrequency,
    bool? playOnLaunch,
    int? kbps,
    int? sleepMinutes,
    int? aheadHours,
    int? storageMegabytes,
    Set<String>? dismissed,
  }) => RadioPrefs(
    lastFrequency: lastFrequency ?? this.lastFrequency,
    playOnLaunch: playOnLaunch ?? this.playOnLaunch,
    kbps: kbps ?? this.kbps,
    sleepMinutes: sleepMinutes ?? this.sleepMinutes,
    aheadHours: aheadHours ?? this.aheadHours,
    storageMegabytes: storageMegabytes ?? this.storageMegabytes,
    dismissed: dismissed ?? this.dismissed,
  );

  @override
  List<Object?> get props => [
    lastFrequency,
    playOnLaunch,
    kbps,
    sleepMinutes,
    aheadHours,
    storageMegabytes,
    dismissed,
  ];
}

class RadioPrefsCubit extends Cubit<RadioPrefs> {
  RadioPrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.radioPrefs';

  static RadioPrefs _restore(AppServices services) {
    final stored = services.preferences.getString(_key(services));
    return stored == null
        ? const RadioPrefs()
        : RadioPrefs.fromJson(jsonDecode(stored) as Json);
  }

  void save(RadioPrefs prefs) {
    if (prefs == state) return;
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
