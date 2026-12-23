import 'package:quizarena/core/core.dart';

/// Game preferences, stored on the device.
class GamePrefs extends Equatable {
  const GamePrefs({
    this.seconds = 20,
    this.roundLength = 5,
    this.showExplanations = true,
    this.autoContinue = false,
  });

  /// Time per question in quick games, survival and custom quizzes.
  final int seconds;
  final int roundLength;
  final bool showExplanations;

  /// Moves on by itself after each answer.
  final bool autoContinue;

  @override
  List<Object?> get props => [
    seconds,
    roundLength,
    showExplanations,
    autoContinue,
  ];
}

class PrefsCubit extends Cubit<GamePrefs> {
  PrefsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static GamePrefs _read(AppServices services) {
    final store = services.preferences;
    final prefix = services.namespace;
    return GamePrefs(
      seconds: store.getInt('$prefix.seconds') ?? 20,
      roundLength: store.getInt('$prefix.roundLength') ?? 5,
      showExplanations: store.getBool('$prefix.explanations') ?? true,
      autoContinue: store.getBool('$prefix.autoContinue') ?? false,
    );
  }

  void change({
    int? seconds,
    int? roundLength,
    bool? showExplanations,
    bool? autoContinue,
  }) {
    final next = GamePrefs(
      seconds: seconds ?? state.seconds,
      roundLength: roundLength ?? state.roundLength,
      showExplanations: showExplanations ?? state.showExplanations,
      autoContinue: autoContinue ?? state.autoContinue,
    );
    final prefix = _services.namespace;
    _services.preferences
      ..setInt('$prefix.seconds', next.seconds)
      ..setInt('$prefix.roundLength', next.roundLength)
      ..setBool('$prefix.explanations', next.showExplanations)
      ..setBool('$prefix.autoContinue', next.autoContinue);
    emit(next);
  }
}
