import 'package:nutrilog/core/core.dart';

import '../../data/prefs_store.dart';
import '../../domain/diary.dart';
import '../../domain/nutrition.dart';
import '../../domain/profile.dart';
import '../../domain/user_prefs.dart';

class PrefsCubit extends Cubit<UserPrefs> {
  PrefsCubit(this._store) : super(_store.read());

  final PrefsStore _store;

  void save(UserPrefs prefs) {
    emit(prefs);
    _store.write(prefs);
  }
}

extension NutritionContext on BuildContext {
  /// Formats [kcal] in the chosen unit.
  String energy(num kcal) =>
      select((PrefsCubit c) => c.state.energy).format(kcal);

  MassUnit get massUnit => select((PrefsCubit c) => c.state.mass);

  /// Watches everything needed to answer questions about any day.
  Diary watchDiary() => Diary(
    entries: watch<CollectionCubit<FoodEntry>>().items,
    targets: watch<CollectionCubit<Targets>>().items,
    workouts: watch<CollectionCubit<Workout>>().items,
    countExercise: select((PrefsCubit c) => c.state.countExercise),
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

  /// Logs [entries] together and offers to take them back.
  void logEntries(List<FoodEntry> entries, String message) {
    final cubit = read<CollectionCubit<FoodEntry>>();
    entries.forEach(cubit.add);
    undoToast(message, () {
      for (final entry in entries) {
        cubit.remove(entry.id);
      }
    });
  }
}
