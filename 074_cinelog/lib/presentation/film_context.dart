import 'package:cinelog/core/core.dart';

import '../domain/community.dart';
import '../domain/film.dart';
import '../domain/viewing.dart';
import 'cubits/preferences_cubit.dart';

/// Shorthand for the user's data. The getters subscribe, so call them from
/// `build`; the methods are for callbacks.
extension FilmContext on BuildContext {
  List<T> all<T extends Entity>() => watch<CollectionCubit<T>>().items;

  CollectionCubit<T> store<T extends Entity>() => read<CollectionCubit<T>>();

  Diary get diary => Diary(all<Viewing>());

  CinemaPreferences get prefs => watch<PreferencesCubit>().state;

  List<Activity> get activity => buildActivity(
    films: all<Film>(),
    diary: diary,
    members: all<Member>(),
    reviews: all<MemberReview>(),
    now: DateTime.now(),
  );

  /// Removes an item and offers to put it back.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = store<T>()..remove(item.id);
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.add(item),
          ),
        ),
      );
  }
}
