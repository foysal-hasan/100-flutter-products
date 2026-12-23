import 'answer_check.dart';
import 'word.dart';

enum WordFilter {
  all('All'),
  due('Due now'),
  starred('Starred'),
  learning('Learning'),
  mastered('Mastered');

  const WordFilter(this.label);

  final String label;
}

enum WordSort {
  course('Course order'),
  alphabetical('A to Z'),
  weakest('Weakest first'),
  nextReview('Next review');

  const WordSort(this.label);

  final String label;
}

/// Search, filter and order of the word list.
class WordQuery {
  const WordQuery({
    this.text = '',
    this.filter = WordFilter.all,
    this.sort = WordSort.course,
  });

  final String text;
  final WordFilter filter;
  final WordSort sort;

  bool get isActive => text.trim().isNotEmpty || filter != WordFilter.all;

  WordQuery copyWith({String? text, WordFilter? filter, WordSort? sort}) =>
      WordQuery(
        text: text ?? this.text,
        filter: filter ?? this.filter,
        sort: sort ?? this.sort,
      );

  /// Words the learner has met that match. Search ignores accents.
  List<(Word, WordMemory)> apply(
    List<Word> words,
    List<WordMemory> memories,
    DateTime now,
  ) {
    final byId = {for (final m in memories) m.id: m};
    final needle = stripAccents(normaliseAnswer(text));
    final found = <(Word, WordMemory)>[
      for (final word in words)
        if (byId[word.id] case final memory? when memory.stage > 0)
          if (stripAccents(
            '${word.withArticle} ${word.english}'.toLowerCase(),
          ).contains(needle))
            if (_passes(memory, now)) (word, memory),
    ];
    switch (sort) {
      case WordSort.course:
        break;
      case WordSort.alphabetical:
        found.sort(
          (a, b) =>
              stripAccents(a.$1.spanish).compareTo(stripAccents(b.$1.spanish)),
        );
      case WordSort.weakest:
        found.sort((a, b) {
          final byStage = a.$2.stage.compareTo(b.$2.stage);
          return byStage != 0
              ? byStage
              : a.$2.accuracy.compareTo(b.$2.accuracy);
        });
      case WordSort.nextReview:
        found.sort((a, b) => a.$2.dueAt.compareTo(b.$2.dueAt));
    }
    return found;
  }

  bool _passes(WordMemory memory, DateTime now) => switch (filter) {
    WordFilter.all => true,
    WordFilter.due => memory.isDue(now),
    WordFilter.starred => memory.starred,
    WordFilter.learning => memory.strength == Strength.learning,
    WordFilter.mastered => memory.strength == Strength.mastered,
  };
}
