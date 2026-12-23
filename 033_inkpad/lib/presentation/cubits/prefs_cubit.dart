import 'package:inkpad/core/core.dart';

import '../../domain/note_query.dart';

enum TextSize {
  small('Small', 0.92),
  normal('Normal', 1),
  large('Large', 1.18);

  const TextSize(this.label, this.scale);

  final String label;
  final double scale;
}

class InkpadPrefs extends Equatable {
  const InkpadPrefs({
    this.grid = true,
    this.sort = NoteSort.edited,
    this.textSize = TextSize.normal,
    this.trashDays = 30,
    this.showPrompt = true,
    this.recentSearches = const [],
  });

  /// Cards in two columns instead of a list.
  final bool grid;
  final NoteSort sort;

  /// Applies to reading and writing, not to the interface.
  final TextSize textSize;

  /// Days before trashed notes are deleted for good.
  final int trashDays;
  final bool showPrompt;
  final List<String> recentSearches;

  InkpadPrefs copyWith({
    bool? grid,
    NoteSort? sort,
    TextSize? textSize,
    int? trashDays,
    bool? showPrompt,
    List<String>? recentSearches,
  }) => InkpadPrefs(
    grid: grid ?? this.grid,
    sort: sort ?? this.sort,
    textSize: textSize ?? this.textSize,
    trashDays: trashDays ?? this.trashDays,
    showPrompt: showPrompt ?? this.showPrompt,
    recentSearches: recentSearches ?? this.recentSearches,
  );

  @override
  List<Object?> get props => [
    grid,
    sort,
    textSize,
    trashDays,
    showPrompt,
    recentSearches,
  ];
}

class PrefsCubit extends Cubit<InkpadPrefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s, String name) =>
      '${s.namespace}.prefs.$name';

  static InkpadPrefs _restore(AppServices s) {
    const defaults = InkpadPrefs();
    final p = s.preferences;
    return InkpadPrefs(
      grid: p.getBool(_key(s, 'grid')) ?? defaults.grid,
      sort:
          NoteSort.values.asNameMap()[p.getString(_key(s, 'sort'))] ??
          defaults.sort,
      textSize:
          TextSize.values.asNameMap()[p.getString(_key(s, 'size'))] ??
          defaults.textSize,
      trashDays: p.getInt(_key(s, 'trash')) ?? defaults.trashDays,
      showPrompt: p.getBool(_key(s, 'prompt')) ?? defaults.showPrompt,
      recentSearches: p.getStringList(_key(s, 'recent')) ?? const [],
    );
  }

  Future<void> save(InkpadPrefs next) async {
    emit(next);
    final p = _services.preferences;
    await p.setBool(_key(_services, 'grid'), next.grid);
    await p.setString(_key(_services, 'sort'), next.sort.name);
    await p.setString(_key(_services, 'size'), next.textSize.name);
    await p.setInt(_key(_services, 'trash'), next.trashDays);
    await p.setBool(_key(_services, 'prompt'), next.showPrompt);
    await p.setStringList(_key(_services, 'recent'), next.recentSearches);
  }

  /// Puts [text] in front of the recent searches and keeps the last six.
  void rememberSearch(String text) {
    final term = text.trim();
    if (term.length < 2) return;
    save(
      state.copyWith(
        recentSearches: {term, ...state.recentSearches}.take(6).toList(),
      ),
    );
  }
}
