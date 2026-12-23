import 'package:wordsmith/core/core.dart';

import '../domain/progress.dart';
import '../domain/quiz.dart';
import '../domain/reader_settings.dart';
import '../domain/review.dart';
import '../domain/sentence.dart';
import '../domain/word.dart';
import '../domain/word_book.dart';
import 'cubits/settings_cubit.dart';

extension BookContext on BuildContext {
  /// Rebuilds the caller when the dictionary or the reader's progress changes.
  WordBook watchBook() => _book(<T extends Entity>() {
    return watch<CollectionCubit<T>>().items;
  });

  WordBook readBook() => _book(<T extends Entity>() {
    return read<CollectionCubit<T>>().items;
  });

  WordBook _book(List<T> Function<T extends Entity>() of) => WordBook(
    now: DateTime.now(),
    words: of<Word>(),
    roots: of<Root>(),
    lists: of<WordList>(),
    reviews: of<Review>(),
    days: of<StudyDay>(),
    sentences: of<Sentence>(),
    results: of<QuizResult>().toList()..sort((a, b) => b.at.compareTo(a.at)),
  );

  ReaderSettings get settings => watch<ReaderSettingsCubit>().state;

  /// Removes [item] and offers to restore it. Safe to call before a pop.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = read<CollectionCubit<T>>()..remove(item.id);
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
