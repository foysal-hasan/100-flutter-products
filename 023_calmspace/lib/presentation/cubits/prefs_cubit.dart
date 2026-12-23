import 'package:calmspace/core/core.dart';

import '../../data/prefs_store.dart';
import '../../domain/course.dart';
import '../../domain/letters.dart';
import '../../domain/practice.dart';
import '../../domain/user_prefs.dart';

class PrefsCubit extends Cubit<UserPrefs> {
  PrefsCubit(this._store) : super(_store.read());

  final PrefsStore _store;

  void save(UserPrefs prefs) {
    emit(prefs);
    _store.write(prefs);
  }
}

extension CalmContext on BuildContext {
  UserPrefs get prefs => watch<PrefsCubit>().state;

  /// Watches every practice, newest first.
  List<Sitting> watchSittings() =>
      [...watch<CollectionCubit<Sitting>>().items]
        ..sort((a, b) => b.date.compareTo(a.date));

  List<Letter> watchLetters() => buildLetters(
    sittings: watch<CollectionCubit<Sitting>>().items,
    courses: watch<CollectionCubit<Course>>().items,
    now: DateTime.now(),
    goalMinutes: prefs.goalMinutes,
    grace: prefs.grace,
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
