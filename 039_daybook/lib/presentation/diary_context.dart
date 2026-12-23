import 'package:daybook/core/core.dart';

import '../domain/diary_entry.dart';
import 'cubits/prefs_cubit.dart';

const moodIcons = {
  Mood.awful: Icons.sentiment_very_dissatisfied_rounded,
  Mood.low: Icons.sentiment_dissatisfied_rounded,
  Mood.okay: Icons.sentiment_neutral_rounded,
  Mood.good: Icons.sentiment_satisfied_rounded,
  Mood.great: Icons.sentiment_very_satisfied_rounded,
};

const moodColors = {
  Mood.awful: Color(0xFF7F5A6B),
  Mood.low: Color(0xFFB0705A),
  Mood.okay: Color(0xFFC29A4B),
  Mood.good: Color(0xFF8A9A4A),
  Mood.great: Color(0xFF4F7F5C),
};

/// Colour of a mean mood between 1 and 5.
Color moodColor(double score) {
  final lower = (score.floor() - 1).clamp(0, 4);
  final upper = (lower + 1).clamp(0, 4);
  return Color.lerp(
    moodColors[Mood.values[lower]],
    moodColors[Mood.values[upper]],
    score - score.floor(),
  )!;
}

extension DiaryContext on BuildContext {
  /// Build-time lookups; both subscribe the calling widget.
  DiaryPrefs get prefs => watch<PrefsCubit>().state;
  List<DiaryEntry> watchEntries() =>
      watch<CollectionCubit<DiaryEntry>>().state.items;

  Journal? watchJournal(String id) =>
      watch<CollectionCubit<Journal>>().byId(id);

  void undoable(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );
}

String countLabel(int count, String one, [String? many]) =>
    '${Fmt.number(count)} ${count == 1 ? one : many ?? '${one}s'}';

String longDate(DateTime d) => Fmt.pattern('EEEE, d MMMM y', d);
