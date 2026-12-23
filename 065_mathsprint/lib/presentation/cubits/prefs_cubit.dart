import 'package:mathsprint/core/core.dart';

/// Training preferences and the active player, stored on the device.
class TrainPrefs extends Equatable {
  const TrainPrefs({
    this.playerId,
    this.sprintSeconds = 60,
    this.autoCheck = true,
    this.calculatorPad = false,
    this.showRival = true,
  });

  /// Null until a player was chosen; the first one is used then.
  final String? playerId;
  final int sprintSeconds;

  /// Checks as soon as enough digits are typed.
  final bool autoCheck;

  /// 7 8 9 in the top row, like a calculator, instead of 1 2 3.
  final bool calculatorPad;

  /// Shows the best run as an opponent on the track.
  final bool showRival;

  @override
  List<Object?> get props => [
    playerId,
    sprintSeconds,
    autoCheck,
    calculatorPad,
    showRival,
  ];
}

class PrefsCubit extends Cubit<TrainPrefs> {
  PrefsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static TrainPrefs _read(AppServices services) {
    final store = services.preferences;
    final prefix = services.namespace;
    return TrainPrefs(
      playerId: store.getString('$prefix.playerId'),
      sprintSeconds: store.getInt('$prefix.sprintSeconds') ?? 60,
      autoCheck: store.getBool('$prefix.autoCheck') ?? true,
      calculatorPad: store.getBool('$prefix.calculatorPad') ?? false,
      showRival: store.getBool('$prefix.showRival') ?? true,
    );
  }

  void change({
    String? playerId,
    int? sprintSeconds,
    bool? autoCheck,
    bool? calculatorPad,
    bool? showRival,
  }) {
    final next = TrainPrefs(
      playerId: playerId ?? state.playerId,
      sprintSeconds: sprintSeconds ?? state.sprintSeconds,
      autoCheck: autoCheck ?? state.autoCheck,
      calculatorPad: calculatorPad ?? state.calculatorPad,
      showRival: showRival ?? state.showRival,
    );
    final prefix = _services.namespace;
    if (next.playerId case final id?) {
      _services.preferences.setString('$prefix.playerId', id);
    }
    _services.preferences
      ..setInt('$prefix.sprintSeconds', next.sprintSeconds)
      ..setBool('$prefix.autoCheck', next.autoCheck)
      ..setBool('$prefix.calculatorPad', next.calculatorPad)
      ..setBool('$prefix.showRival', next.showRival);
    emit(next);
  }
}
