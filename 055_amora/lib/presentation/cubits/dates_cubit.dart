import 'dart:async';

import 'package:amora/core/core.dart';

import '../../domain/date_plan.dart';
import 'people_cubit.dart';

/// Date proposals, their answers and private reflections.
class DatesCubit extends CollectionCubit<DatePlan> {
  DatesCubit(super.repository, this._people);

  final PeopleCubit _people;
  final Set<Timer> _timers = {};

  void propose(DatePlan plan) {
    add(plan);
    _people.sendDate(plan.profileId, plan.idea, plan.id);
    late final Timer timer;
    timer = Timer(const Duration(milliseconds: 2200), () {
      _timers.remove(timer);
      final current = byId(plan.id);
      if (isClosed || current?.status != DateStatus.proposed) return;
      update(current!.copyWith(status: DateStatus.accepted));
      _people.receive(plan.profileId, 'Yes! See you there.');
    });
    _timers.add(timer);
  }

  void answer(String id, {required bool isAccepted}) => _change(
    id,
    (p) => p.canAnswer(DateTime.now())
        ? p.copyWith(
            status: isAccepted ? DateStatus.accepted : DateStatus.declined,
          )
        : p,
  );

  void cancel(String id) => _change(
    id,
    (p) => p.canCancel(DateTime.now())
        ? p.copyWith(status: DateStatus.cancelled)
        : p,
  );

  /// Calls off everything still planned with [profileId].
  void cancelAllWith(String profileId) {
    final now = DateTime.now();
    for (final plan in items.where((p) => p.profileId == profileId).toList()) {
      if (plan.canCancel(now)) {
        update(plan.copyWith(status: DateStatus.cancelled));
      }
    }
  }

  void reflect(String id, Afterglow afterglow, String note) =>
      _change(id, (p) => p.copyWith(afterglow: afterglow, note: note.trim()));

  void _change(String id, DatePlan Function(DatePlan plan) change) {
    final plan = byId(id);
    if (plan != null) update(change(plan));
  }

  @override
  Future<void> close() {
    for (final timer in _timers) {
      timer.cancel();
    }
    return super.close();
  }
}
