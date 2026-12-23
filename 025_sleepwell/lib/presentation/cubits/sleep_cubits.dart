import 'package:sleepwell/core/core.dart';

import '../../data/local_store.dart';
import '../../domain/analysis.dart';
import '../../domain/night.dart';
import '../../domain/schedule.dart';

class PlanCubit extends Cubit<SleepPlan> {
  PlanCubit(this._store) : super(_store.readPlan());

  final LocalStore _store;

  void save(SleepPlan plan) {
    emit(plan);
    _store.writePlan(plan);
  }
}

/// Start of the running sleep-mode session; survives closing the app.
class SleepSessionCubit extends Cubit<DateTime?> {
  SleepSessionCubit(this._store) : super(_store.readTime(_key));

  static const _key = 'sessionStart';

  final LocalStore _store;

  void start([DateTime? at]) => _set(at ?? DateTime.now());

  void stop() => _set(null);

  void _set(DateTime? time) {
    emit(time);
    _store.writeTime(_key, time);
  }
}

/// When the notices were last opened.
class NoticesSeenCubit extends Cubit<DateTime?> {
  NoticesSeenCubit(this._store) : super(_store.readTime(_key));

  static const _key = 'noticesSeen';

  final LocalStore _store;

  void markSeen() {
    final now = DateTime.now();
    emit(now);
    _store.writeTime(_key, now);
  }
}

extension SleepContext on BuildContext {
  SleepPlan get plan => watch<PlanCubit>().state;

  /// Watches every night, newest first.
  List<Night> watchNights() =>
      newestFirst(watch<CollectionCubit<Night>>().items);

  List<Nap> watchNaps() =>
      [...watch<CollectionCubit<Nap>>().items]
        ..sort((a, b) => b.start.compareTo(a.start));

  List<RoutineStep> watchRoutine() =>
      [...watch<CollectionCubit<RoutineStep>>().items]
        ..sort((a, b) => a.position.compareTo(b.position));

  /// Minutes owed over the last two weeks.
  int watchDebt() =>
      sleepDebt(watchNights(), watchNaps(), plan.goalMinutes, DateTime.now());

  Tonight watchTonight() => planTonight(
    plan,
    DateTime.now(),
    debtMinutes: watchDebt(),
    routineMinutes: watchRoutine().fold(0, (s, step) => s + step.minutes),
  );

  List<Notice> watchNotices() => buildNotices(
    nights: watchNights(),
    debtMinutes: watchDebt(),
    tonight: watchTonight(),
    plan: plan,
    now: DateTime.now(),
  );

  void undoToast(String message, VoidCallback undo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: undo),
          ),
        );
}
