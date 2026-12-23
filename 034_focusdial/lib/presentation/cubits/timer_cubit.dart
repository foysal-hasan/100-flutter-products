import 'dart:async';

import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../../domain/timer.dart';

/// Runs the timer against the wall clock, so it stays accurate after the app
/// was suspended or closed.
class TimerCubit extends Cubit<TimerState> {
  TimerCubit({
    required this.onSession,
    required this.onChanged,
    this.autoStart = _never,
    this.now = DateTime.now,
  }) : super(const TimerState());

  /// Receives every focus session worth logging.
  final void Function(FocusSession session) onSession;

  /// Called after user actions and phase changes, to persist the state.
  final void Function(TimerState state) onChanged;

  /// Whether the given phase starts by itself after the one before.
  final bool Function(Phase phase) autoStart;
  final DateTime Function() now;
  Timer? _ticker;

  static bool _never(Phase _) => false;

  /// Phases that ended longer ago than this are not followed automatically:
  /// nobody was there to continue.
  static const _attention = Duration(minutes: 1);

  void _apply(TimerState next) {
    emit(next);
    onChanged(next);
    _ticker?.cancel();
    if (next.running) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    }
  }

  /// Continues a saved timer. A phase that ended in the meantime is completed.
  void restore(TimerState saved) {
    _apply(saved);
    if (saved.running) tick();
  }

  void selectPreset(TimerPreset preset) {
    if (preset == state.preset && state.untouched) return;
    _apply(TimerState.idle(preset, taskId: state.taskId));
  }

  /// Sets the length of a focus round that has not started, as if turning the
  /// dial.
  void setMinutes(int minutes) {
    if (!state.untouched || !state.isFocus || state.length == null) return;
    _apply(state.copyWith(length: () => Duration(minutes: minutes)));
  }

  void linkTask(String? id) => _apply(state.copyWith(taskId: () => id));

  void toggle() => state.running ? pause() : start();

  void start() {
    final at = now();
    _apply(
      state.copyWith(
        anchor: () => at.subtract(state.elapsed),
        startedAt: () => state.startedAt ?? at,
      ),
    );
  }

  void pause() => _apply(state.at(now()).copyWith(anchor: () => null));

  /// Discards the current phase and starts the cycle over.
  void reset() => _apply(TimerState.idle(state.preset, taskId: state.taskId));

  void addDistraction(DistractionReason reason) =>
      _apply(state.copyWith(distractions: [...state.distractions, reason]));

  /// Ends the phase now. Focus time so far is logged; it counts as a full round
  /// only when counting up.
  FocusSession? finish() {
    final current = state.at(now());
    final counted = current.isFocus && current.length == null;
    final session = current.toSession(id: newId(), completed: counted);
    if (session != null) onSession(session);
    final next = current.advanced(counted: counted && session != null);
    _apply(next);
    return session;
  }

  void tick() {
    if (!state.running) return;
    final current = state.at(now());
    if (!current.isOver) return emit(current);
    final endedAt = current.endsAt!;
    final finished = current.copyWith(elapsed: current.length);
    final session = finished.toSession(id: newId(), completed: true);
    if (session != null) onSession(session);
    final next = finished.advanced(counted: finished.isFocus);
    _apply(next);
    if (autoStart(next.phase) && now().difference(endedAt) < _attention) {
      start();
    }
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
