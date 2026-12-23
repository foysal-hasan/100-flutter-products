import 'package:codekata/core/core.dart';

import '../domain/challenge.dart';
import '../domain/dojo.dart';
import '../domain/dojo_settings.dart';
import '../domain/kata.dart';
import '../domain/progress.dart';
import 'cubits/settings_cubit.dart';

const _trackColors = {
  'Dart': (Color(0xFF38BDF8), Color(0xFF0369A1)),
  'Python': (Color(0xFFFACC15), Color(0xFF8A6100)),
  'JavaScript': (Color(0xFFFB923C), Color(0xFFB45309)),
  'SQL': (Color(0xFFC4B5FD), Color(0xFF6D28D9)),
};

extension DojoContext on BuildContext {
  /// Rebuilds the caller when content or progress changes.
  Dojo watchDojo() => _dojo(<T extends Entity>() {
    return watch<CollectionCubit<T>>().items;
  });

  Dojo readDojo() => _dojo(<T extends Entity>() {
    return read<CollectionCubit<T>>().items;
  });

  Dojo _dojo(List<T> Function<T extends Entity>() of) => Dojo(
    now: DateTime.now(),
    challenges: of<Challenge>(),
    katas: of<Kata>(),
    concepts: of<Concept>(),
    snippets: of<Snippet>().toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
    days: of<PracticeDay>(),
    sprints: of<SprintResult>().toList()..sort((a, b) => b.at.compareTo(a.at)),
    attempts: of<Attempt>(),
    recalls: of<Recall>(),
  );

  DojoSettings get settings => watch<DojoSettingsCubit>().state;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Colour of a language, readable on the current background.
  Color trackColor(String track) {
    final pair = _trackColors[track];
    return pair == null
        ? colors.primary
        : isDark
        ? pair.$1
        : pair.$2;
  }

  /// Green for passed tests and links. The brand green is too pale on white.
  Color get pass => isDark ? const Color(0xFF34D399) : const Color(0xFF047857);

  Color difficultyColor(Difficulty d) => switch (d) {
    Difficulty.warmUp => colors.onSurfaceVariant,
    Difficulty.basic => pass,
    Difficulty.medium =>
      isDark ? const Color(0xFFFBBF24) : const Color(0xFF945600),
    Difficulty.hard =>
      isDark ? const Color(0xFFC4B5FD) : const Color(0xFF6D28D9),
  };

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
