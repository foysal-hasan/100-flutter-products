import 'package:goalpot/core/core.dart';

import '../domain/alerts.dart';
import '../domain/goal.dart';
import '../domain/money.dart';
import 'cubits/prefs_cubit.dart';

/// Shortcuts to app state. `watch` variants belong in build methods.
extension Pots on BuildContext {
  Prefs get prefs => watch<PrefsCubit>().state;

  String money(num value, {int decimals = 2}) =>
      prefs.money(value, decimals: decimals);

  List<T> watchAll<T extends Entity>() =>
      watch<CollectionCubit<T>>().state.items;

  CollectionCubit<T> store<T extends Entity>() => read<CollectionCubit<T>>();

  /// All pots with their progress, in the user's order.
  List<GoalProgress> watchPots() {
    final entries = watchAll<Entry>();
    final now = DateTime.now();
    return [
      for (final g in [
        ...watchAll<Goal>(),
      ]..sort((a, b) => a.priority.compareTo(b.priority)))
        GoalProgress(g, entries, now),
    ];
  }

  List<PotAlert> watchAlerts() {
    final settings = prefs;
    return potAlerts(
      watchPots(),
      DateTime.now(),
      warnWhenBehind: settings.warnWhenBehind,
    ).where((a) => !settings.dismissed.contains(a.id)).toList();
  }

  void undoable(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );

  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = store<T>()..remove(item.id);
    undoable(message, () => cubit.add(item));
  }

  /// Adds [entries] together and offers to take all of them back.
  void addEntries(List<Entry> entries, String message) {
    final cubit = store<Entry>();
    entries.forEach(cubit.add);
    undoable(message, () {
      for (final e in entries) {
        cubit.remove(e.id);
      }
    });
  }

  /// Removes an entry; both halves when it belongs to a move.
  void removeEntry(Entry entry) {
    final cubit = store<Entry>();
    final group = entry.moveId == null
        ? [entry]
        : cubit.items.where((e) => e.moveId == entry.moveId).toList();
    for (final e in group) {
      cubit.remove(e.id);
    }
    undoable(
      entry.moveId == null ? 'Entry removed' : 'Move reversed',
      () => group.forEach(cubit.add),
    );
  }
}

const goalIcons = <String, IconData>{
  'travel': Icons.flight_takeoff_rounded,
  'shield': Icons.umbrella_rounded,
  'laptop': Icons.laptop_mac_rounded,
  'bike': Icons.pedal_bike_rounded,
  'art': Icons.palette_rounded,
  'home': Icons.cottage_rounded,
  'gift': Icons.card_giftcard_rounded,
  'music': Icons.music_note_rounded,
  'car': Icons.directions_car_rounded,
  'baby': Icons.child_friendly_rounded,
  'school': Icons.school_rounded,
  'pet': Icons.pets_rounded,
};

const goalColors = [
  0xFF7C3AED,
  0xFF0D9488,
  0xFF2563EB,
  0xFFEA580C,
  0xFFDB2777,
  0xFFB45309,
  0xFFE11D48,
  0xFF4F46E5,
];

IconData goalIcon(Goal? goal) => goalIcons[goal?.icon] ?? Icons.savings_rounded;

/// Pot colour, lifted in dark mode so it stays legible.
Color potTone(BuildContext context, Goal? goal) {
  if (goal == null) return context.colors.onSurfaceVariant;
  final color = Color(goal.color);
  if (Theme.of(context).brightness == Brightness.light) return color;
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness(hsl.lightness.clamp(0.66, 1.0)).toColor();
}

/// "12 days left", "3 months left", "5 days ago".
String timeLeft(DateTime date) {
  final days = daysBetween(DateTime.now(), date);
  return switch (days) {
    0 => 'today',
    1 => '1 day left',
    < 0 => '${-days} days ago',
    < 60 => '$days days left',
    < 730 => '${(days / 30.44).round()} months left',
    _ => '${Fmt.number(days / 365.25, decimals: 1)} years left',
  };
}
