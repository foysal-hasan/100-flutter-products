import 'package:hydrate/core/core.dart';

import '../../data/prefs_store.dart';
import '../../domain/hydration.dart';
import '../../domain/hydration_book.dart';
import '../../domain/user_prefs.dart';

class PrefsCubit extends Cubit<UserPrefs> {
  PrefsCubit(this._store) : super(_store.read());

  final PrefsStore _store;

  void save(UserPrefs prefs) {
    emit(prefs);
    _store.write(prefs);
  }
}

extension HydrationContext on BuildContext {
  VolumeUnit get unit => select((PrefsCubit c) => c.state.unit);

  /// Watches everything needed to answer questions about any day.
  HydrationBook watchBook() => HydrationBook(
    drinks: watch<CollectionCubit<Drink>>().items,
    beverages: watch<CollectionCubit<Beverage>>().items,
    goals: watch<CollectionCubit<GoalChange>>().items,
    boosts: watch<CollectionCubit<DayBoost>>().items,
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

  /// Logs [drink] and offers to take it back.
  void logDrink(Drink drink, String label) {
    final drinks = read<CollectionCubit<Drink>>()..add(drink);
    undoToast('$label added', () => drinks.remove(drink.id));
  }

  /// Creates or replaces the boost for its day.
  void saveBoost(DayBoost boost) {
    final boosts = read<CollectionCubit<DayBoost>>();
    boosts.byId(boost.id) == null ? boosts.add(boost) : boosts.update(boost);
  }
}
