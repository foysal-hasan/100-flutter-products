import 'dart:async';

import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/alarm.dart';
import 'countdowns_cubit.dart';

/// Something that is ringing right now.
class Ring extends Equatable {
  const Ring({
    required this.id,
    required this.title,
    required this.subtitle,
    this.alarm,
  });

  final String id;
  final String title;
  final String subtitle;

  /// Null for a finished countdown.
  final Alarm? alarm;

  @override
  List<Object?> get props => [id, title, subtitle, alarm];
}

/// Checks alarms and countdowns every second while the app is open.
class RingerCubit extends Cubit<Ring?> {
  RingerCubit({required this.alarms, required this.countdowns}) : super(null) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => check());
  }

  final CollectionCubit<Alarm> alarms;
  final CountdownsCubit countdowns;
  late final Timer _timer;
  DateTime _checkedAt = DateTime.now().toUtc();
  final Map<Alarm, DateTime> _snoozed = {};

  /// Rings the first alarm or timer that came due since the last check.
  void check() {
    if (state != null) return;
    final now = DateTime.now().toUtc();
    final since = _checkedAt;
    _checkedAt = now;
    for (final timer in countdowns.state) {
      if (timer.isRunning && timer.isDoneAt(now)) {
        countdowns.settle(timer);
        emit(
          Ring(
            id: 'timer-${timer.id}',
            title: timer.label,
            subtitle: 'Timer finished',
          ),
        );
        return;
      }
    }
    for (final alarm in alarms.items) {
      final city = catalogCity(alarm.cityId);
      final snoozedUntil = _snoozed[alarm];
      final isDue =
          alarm.isEnabled && !alarm.nextRing(city, since).isAfter(now) ||
          snoozedUntil != null && !snoozedUntil.isAfter(now);
      if (!isDue) continue;
      _snoozed.remove(alarm);
      emit(
        Ring(
          id: 'alarm-${alarm.id}-${now.toIso8601String()}',
          title: alarm.label,
          subtitle: 'Alarm, ${city.name} time',
          alarm: alarm,
        ),
      );
      return;
    }
  }

  void snooze(Duration duration) {
    final alarm = state?.alarm;
    if (alarm != null) _snoozed[alarm] = DateTime.now().toUtc().add(duration);
    emit(null);
  }

  void dismiss() {
    final alarm = state?.alarm;
    if (alarm != null && alarm.isOneOff) {
      alarms.update(alarm.copyWith(isEnabled: false));
    }
    emit(null);
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
