import 'package:pageturner/core/core.dart';

import '../domain/annotations.dart';
import '../domain/book.dart';
import '../domain/habit.dart';
import '../domain/progress.dart';
import 'cubits/settings_cubit.dart';

/// Shorthand for the reader's data. The getters subscribe, so call them from
/// `build`; the methods are for callbacks.
extension LibraryContext on BuildContext {
  List<T> all<T extends Entity>() => watch<CollectionCubit<T>>().items;

  CollectionCubit<T> store<T extends Entity>() => read<CollectionCubit<T>>();

  ReaderSettings get settings => watch<SettingsCubit>().state;

  ReadingProgress progressOf(String bookId) =>
      watch<CollectionCubit<ReadingProgress>>().byId(bookId) ??
      ReadingProgress(id: bookId);

  /// Words per minute, measured from recent days.
  int get speed => readingSpeed(all<ReadingDay>());

  List<Highlight> highlightsOf(String bookId) =>
      all<Highlight>().where((h) => h.bookId == bookId).toList()
        ..sort((a, b) => a.at.compareTo(b.at));

  void saveProgress(ReadingProgress progress) =>
      store<ReadingProgress>().put(progress);

  void toggleInLibrary(Book book) {
    store<Book>().update(book.copyWith(isInLibrary: !book.isInLibrary));
    toast(
      book.isInLibrary ? 'Removed from your library' : 'Added to your library',
    );
  }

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

extension Upsert<T extends Entity> on CollectionCubit<T> {
  /// Updates the record, or creates it on first use.
  void put(T item) => byId(item.id) == null ? add(item) : update(item);
}

/// `1 h 5 min` or `12 min`.
String readingTime(int minutes) => minutes < 60
    ? '$minutes min'
    : minutes % 60 == 0
    ? '${minutes ~/ 60} h'
    : '${minutes ~/ 60} h ${minutes % 60} min';
