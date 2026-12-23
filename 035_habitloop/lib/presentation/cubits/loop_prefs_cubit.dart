import 'package:habitloop/core/core.dart';

class LoopPrefs extends Equatable {
  const LoopPrefs({
    this.dayStartHour = 0,
    this.hideDone = false,
    this.celebrate = true,
    this.haptics = true,
    this.readNudges = const {},
  });

  /// Hour at which a new day begins. Before it, yesterday is still "today".
  final int dayStartHour;

  /// Hide finished habits on the Today page.
  final bool hideDone;
  final bool celebrate;
  final bool haptics;
  final Set<String> readNudges;

  DateTime todayAt(DateTime now) =>
      now.subtract(Duration(hours: dayStartHour)).dateOnly;

  LoopPrefs copyWith({
    int? dayStartHour,
    bool? hideDone,
    bool? celebrate,
    bool? haptics,
    Set<String>? readNudges,
  }) => LoopPrefs(
    dayStartHour: dayStartHour ?? this.dayStartHour,
    hideDone: hideDone ?? this.hideDone,
    celebrate: celebrate ?? this.celebrate,
    haptics: haptics ?? this.haptics,
    readNudges: readNudges ?? this.readNudges,
  );

  @override
  List<Object?> get props => [
    dayStartHour,
    hideDone,
    celebrate,
    haptics,
    readNudges,
  ];
}

class LoopPrefsCubit extends Cubit<LoopPrefs> {
  LoopPrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s, String name) =>
      '${s.namespace}.prefs.$name';

  static LoopPrefs _restore(AppServices s) {
    const defaults = LoopPrefs();
    final p = s.preferences;
    return LoopPrefs(
      dayStartHour: p.getInt(_key(s, 'dayStart')) ?? defaults.dayStartHour,
      hideDone: p.getBool(_key(s, 'hideDone')) ?? defaults.hideDone,
      celebrate: p.getBool(_key(s, 'celebrate')) ?? defaults.celebrate,
      haptics: p.getBool(_key(s, 'haptics')) ?? defaults.haptics,
      readNudges: {...?p.getStringList(_key(s, 'read'))},
    );
  }

  Future<void> save(LoopPrefs next) async {
    emit(next);
    final p = _services.preferences;
    await p.setInt(_key(_services, 'dayStart'), next.dayStartHour);
    await p.setBool(_key(_services, 'hideDone'), next.hideDone);
    await p.setBool(_key(_services, 'celebrate'), next.celebrate);
    await p.setBool(_key(_services, 'haptics'), next.haptics);
    await p.setStringList(_key(_services, 'read'), next.readNudges.toList());
  }

  /// Marks [ids] read and forgets everything not in [current].
  void markRead(Iterable<String> ids, Iterable<String> current) => save(
    state.copyWith(
      readNudges: {...state.readNudges, ...ids}.intersection(current.toSet()),
    ),
  );
}
