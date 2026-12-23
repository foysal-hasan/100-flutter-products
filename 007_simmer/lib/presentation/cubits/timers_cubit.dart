import 'package:simmer/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/kitchen_timer.dart';

/// Kitchen timers that keep running while the user moves around the app.
class TimersCubit extends Cubit<List<KitchenTimer>> {
  TimersCubit() : super(const []);

  KitchenTimer? find(String id) => state.where((t) => t.id == id).firstOrNull;

  void start(String id, String label, Duration length) {
    final now = Clock.now();
    final timer =
        find(id) ?? KitchenTimer(id: id, label: label, length: length);
    emit([...state.where((t) => t.id != id), timer.start(now)]);
  }

  void pause(String id) => _replace(id, (t) => t.pause(Clock.now()));

  void resume(String id) => _replace(id, (t) => t.start(Clock.now()));

  void extend(String id) => _replace(id, (t) => t.extend(Clock.now()));

  void remove(String id) => emit(state.where((t) => t.id != id).toList());

  void _replace(String id, KitchenTimer Function(KitchenTimer) change) =>
      emit([for (final t in state) t.id == id ? change(t) : t]);
}
