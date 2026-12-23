import 'dart:convert';

import 'package:worldclock/core/core.dart';

class StopwatchState extends Equatable {
  const StopwatchState({
    this.startedAt,
    this.banked = Duration.zero,
    this.laps = const [],
  });

  /// Set while running.
  final DateTime? startedAt;

  /// Time from earlier runs, before the last pause.
  final Duration banked;

  /// Completed lap times in order.
  final List<Duration> laps;

  bool get isRunning => startedAt != null;
  bool get isFresh => startedAt == null && banked == Duration.zero;

  Duration elapsedAt(DateTime now) =>
      startedAt == null ? banked : banked + now.difference(startedAt!);

  Duration currentLapAt(DateTime now) =>
      laps.fold(elapsedAt(now), (left, lap) => left - lap);

  @override
  List<Object?> get props => [startedAt, banked, laps];
}

/// Stopwatch that keeps running across screens and restarts, because only
/// instants are stored.
class StopwatchCubit extends Cubit<StopwatchState> {
  StopwatchCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  String get _key => '${_services.namespace}.stopwatch';

  static StopwatchState _restore(AppServices services) {
    final stored = services.preferences.getString(
      '${services.namespace}.stopwatch',
    );
    if (stored == null) return const StopwatchState();
    final json = jsonDecode(stored) as Json;
    final startedAt = json['startedAt'] as String?;
    return StopwatchState(
      startedAt: startedAt == null ? null : DateTime.parse(startedAt),
      banked: Duration(milliseconds: json['bankedMs'] as int),
      laps: [
        for (final ms in json['lapsMs'] as List<dynamic>)
          Duration(milliseconds: ms as int),
      ],
    );
  }

  void toggle() {
    final now = DateTime.now();
    _save(
      state.isRunning
          ? StopwatchState(banked: state.elapsedAt(now), laps: state.laps)
          : StopwatchState(
              startedAt: now,
              banked: state.banked,
              laps: state.laps,
            ),
    );
  }

  void lap() => _save(
    StopwatchState(
      startedAt: state.startedAt,
      banked: state.banked,
      laps: [...state.laps, state.currentLapAt(DateTime.now())],
    ),
  );

  void reset() => _save(const StopwatchState());

  void _save(StopwatchState next) {
    emit(next);
    _services.preferences.setString(
      _key,
      jsonEncode({
        'startedAt': next.startedAt?.toIso8601String(),
        'bankedMs': next.banked.inMilliseconds,
        'lapsMs': [for (final lap in next.laps) lap.inMilliseconds],
      }),
    );
  }
}
