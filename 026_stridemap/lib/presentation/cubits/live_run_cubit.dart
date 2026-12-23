import 'dart:async';
import 'dart:math' as math;

import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/run.dart';

/// Choices made before a run starts.
class RunSetup extends Equatable {
  const RunSetup({
    this.type = RunType.easy,
    this.goalKm,
    this.targetPace,
    this.route,
    this.shoeId,
    this.ghost,
  });

  final RunType type;
  final double? goalKm;
  final int? targetPace;
  final SavedRoute? route;
  final String? shoeId;

  /// Earlier run to race against.
  final Run? ghost;

  @override
  List<Object?> get props => [type, goalKm, targetPace, route, shoeId, ghost];
}

class LiveRunState extends Equatable {
  const LiveRunState({
    this.countdown = 0,
    this.seconds = 0,
    this.distanceKm = 0,
    this.splits = const [],
    this.elevation = const [20],
    this.isRunning = true,
  });

  /// Seconds until the clock starts.
  final int countdown;
  final int seconds;
  final double distanceKm;
  final List<int> splits;
  final List<int> elevation;
  final bool isRunning;

  double get pace => averagePace(seconds, distanceKm);

  LiveRunState _with({int? countdown, bool? isRunning}) => LiveRunState(
    countdown: countdown ?? this.countdown,
    seconds: seconds,
    distanceKm: distanceKm,
    splits: splits,
    elevation: elevation,
    isRunning: isRunning ?? this.isRunning,
  );

  @override
  List<Object?> get props => [
    countdown,
    seconds,
    distanceKm,
    splits,
    elevation,
    isRunning,
  ];
}

/// Simulates GPS samples: each real second advances the run by [step] seconds.
class LiveRunCubit extends Cubit<LiveRunState> {
  LiveRunCubit({
    this.setup = const RunSetup(),
    int countdown = 0,
    this.step = 10,
  }) : routeSeed = setup.route?.seed ?? math.Random().nextInt(1000),
       startedAt = DateTime.now(),
       super(LiveRunState(countdown: countdown)) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  final RunSetup setup;
  final int step;
  final int routeSeed;
  final DateTime startedAt;
  late final Timer _timer;

  void tick() {
    if (state.countdown > 0) {
      emit(state._with(countdown: state.countdown - 1));
      return;
    }
    if (!state.isRunning) return;
    final seconds = state.seconds + step;
    final base = setup.targetPace ?? 330;
    final pace = base + 14 * math.sin(seconds / 180);
    final distance = state.distanceKm + step / pace;
    final splits = [...state.splits];
    if (distance.floor() > splits.length) {
      splits.add(seconds - splits.fold<int>(0, (a, b) => a + b));
    }
    final elevation = (distance * 3).floor() >= state.elevation.length
        ? [
            ...state.elevation,
            (20 + 9 * math.sin(distance * 1.4 + routeSeed)).round(),
          ]
        : state.elevation;
    emit(
      LiveRunState(
        seconds: seconds,
        distanceKm: distance,
        splits: splits,
        elevation: elevation,
      ),
    );
  }

  void togglePause() => emit(state._with(isRunning: !state.isRunning));

  void skipCountdown() => emit(state._with(countdown: 0));

  /// Seconds ahead of the ghost (negative when behind), or null without one.
  int? get ghostGap {
    final time = setup.ghost?.timeAt(state.distanceKm);
    return time == null ? null : (time - state.seconds).round();
  }

  Run finish() => Run(
    id: newId(),
    title:
        setup.route?.name ??
        switch (startedAt.hour) {
          < 11 => 'Morning run',
          < 17 => 'Afternoon run',
          _ => 'Evening run',
        },
    type: setup.type,
    startedAt: startedAt,
    distanceKm: state.distanceKm,
    seconds: state.seconds,
    splits: state.splits,
    elevation: state.elevation,
    routeSeed: routeSeed,
    routeId: setup.route?.id,
    shoeId: setup.shoeId,
  );

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
