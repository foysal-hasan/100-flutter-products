import 'package:trailmark/core/core.dart';

import '../../domain/trail.dart';

class HikerSettings extends Equatable {
  const HikerSettings({
    this.imperial = false,
    this.pace = Pace.steady,
    this.weeklyGoal = 12,
    this.sunsetMargin = 60,
    this.readInbox = const {},
  });

  final bool imperial;
  final Pace pace;

  /// Kilometres per week.
  final int weeklyGoal;

  /// Minutes a hike should end before sunset.
  final int sunsetMargin;
  final Set<String> readInbox;

  Duration get margin => Duration(minutes: sunsetMargin);

  String distance(double km) => imperial
      ? '${(km * 0.621371).toStringAsFixed(1)} mi'
      : '${km.toStringAsFixed(1)} km';

  String height(double metres) => imperial
      ? '${Fmt.number(metres * 3.28084)} ft'
      : '${Fmt.number(metres)} m';

  HikerSettings copyWith({
    bool? imperial,
    Pace? pace,
    int? weeklyGoal,
    int? sunsetMargin,
    Set<String>? readInbox,
  }) => HikerSettings(
    imperial: imperial ?? this.imperial,
    pace: pace ?? this.pace,
    weeklyGoal: weeklyGoal ?? this.weeklyGoal,
    sunsetMargin: sunsetMargin ?? this.sunsetMargin,
    readInbox: readInbox ?? this.readInbox,
  );

  @override
  List<Object?> get props => [
    imperial,
    pace,
    weeklyGoal,
    sunsetMargin,
    readInbox,
  ];
}

/// Persisted hiking preferences and inbox read state.
class SettingsCubit extends Cubit<HikerSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static HikerSettings _restore(AppServices services) {
    final p = services.preferences;
    final n = services.namespace;
    const fallback = HikerSettings();
    return HikerSettings(
      imperial: p.getBool('$n.imperial') ?? fallback.imperial,
      pace: Pace.values.asNameMap()[p.getString('$n.pace')] ?? fallback.pace,
      weeklyGoal: p.getInt('$n.weeklyGoal') ?? fallback.weeklyGoal,
      sunsetMargin: p.getInt('$n.sunsetMargin') ?? fallback.sunsetMargin,
      readInbox: (p.getStringList('$n.readInbox') ?? const []).toSet(),
    );
  }

  void change(HikerSettings next) {
    emit(next);
    final n = _services.namespace;
    _services.preferences
      ..setBool('$n.imperial', next.imperial)
      ..setString('$n.pace', next.pace.name)
      ..setInt('$n.weeklyGoal', next.weeklyGoal)
      ..setInt('$n.sunsetMargin', next.sunsetMargin)
      ..setStringList('$n.readInbox', next.readInbox.toList());
  }

  void markRead(Iterable<String> ids) =>
      change(state.copyWith(readInbox: {...state.readInbox, ...ids}));
}
