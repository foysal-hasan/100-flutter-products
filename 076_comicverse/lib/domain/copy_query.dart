import 'package:comicverse/core/core.dart';

import 'library.dart';

enum CopySort {
  value('Highest value'),
  gain('Best gain'),
  recent('Recently added'),
  title('Title');

  const CopySort(this.label);

  final String label;
}

/// Search, storage filter and ordering of owned copies.
class CopyQuery extends Equatable {
  const CopyQuery({
    this.text = '',
    this.onlyKeys = false,
    this.onlyUnfiled = false,
    this.sort = CopySort.value,
  });

  final String text;
  final bool onlyKeys;
  final bool onlyUnfiled;
  final CopySort sort;

  CopyQuery copyWith({
    String? text,
    bool? onlyKeys,
    bool? onlyUnfiled,
    CopySort? sort,
  }) => CopyQuery(
    text: text ?? this.text,
    onlyKeys: onlyKeys ?? this.onlyKeys,
    onlyUnfiled: onlyUnfiled ?? this.onlyUnfiled,
    sort: sort ?? this.sort,
  );

  List<Copy> apply(Library library) {
    final needle = text.trim().toLowerCase();
    String title(Copy c) => library.seriesOf(c.ref.seriesId)?.title ?? '';
    bool isKey(Copy c) =>
        library.seriesOf(c.ref.seriesId)?.keyIssues.containsKey(c.ref.issue) ??
        false;
    return library.copies
        .where(
          (c) =>
              (!onlyKeys || isKey(c)) &&
              (!onlyUnfiled || library.boxOf(c.boxId) == null) &&
              '${title(c)} #${c.ref.issue} ${c.variant}'.toLowerCase().contains(
                needle,
              ),
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          CopySort.value => library.valueOf(b).compareTo(library.valueOf(a)),
          CopySort.gain => (library.valueOf(b) - b.paidCents).compareTo(
            library.valueOf(a) - a.paidCents,
          ),
          CopySort.recent => b.acquired.compareTo(a.acquired),
          CopySort.title =>
            title(a) == title(b)
                ? a.ref.issue.compareTo(b.ref.issue)
                : title(a).compareTo(title(b)),
        },
      );
  }

  @override
  List<Object?> get props => [text, onlyKeys, onlyUnfiled, sort];
}
