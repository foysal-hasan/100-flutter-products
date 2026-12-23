import 'package:flutter/services.dart';
import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import '../cubits/loop_prefs_cubit.dart';

extension HabitIconData on HabitIcon {
  IconData get data => switch (this) {
    HabitIcon.water => Icons.water_drop_rounded,
    HabitIcon.run => Icons.directions_run_rounded,
    HabitIcon.read => Icons.menu_book_rounded,
    HabitIcon.meditate => Icons.self_improvement_rounded,
    HabitIcon.sleep => Icons.bedtime_rounded,
    HabitIcon.music => Icons.music_note_rounded,
    HabitIcon.food => Icons.restaurant_rounded,
    HabitIcon.write => Icons.edit_rounded,
    HabitIcon.walk => Icons.directions_walk_rounded,
    HabitIcon.gym => Icons.fitness_center_rounded,
    HabitIcon.study => Icons.school_rounded,
    HabitIcon.clean => Icons.cleaning_services_rounded,
    HabitIcon.phone => Icons.smartphone_rounded,
    HabitIcon.coffee => Icons.coffee_rounded,
    HabitIcon.plant => Icons.local_florist_rounded,
    HabitIcon.money => Icons.savings_rounded,
  };
}

extension DayPartIcon on DayPart {
  IconData get icon => switch (this) {
    DayPart.morning => Icons.wb_twilight_rounded,
    DayPart.afternoon => Icons.wb_sunny_rounded,
    DayPart.evening => Icons.nights_stay_rounded,
    DayPart.anytime => Icons.all_inclusive_rounded,
  };
}

const moodFaces = [
  Icons.sentiment_very_dissatisfied_rounded,
  Icons.sentiment_dissatisfied_rounded,
  Icons.sentiment_neutral_rounded,
  Icons.sentiment_satisfied_rounded,
  Icons.sentiment_very_satisfied_rounded,
];

const moodNames = ['Rough', 'Low', 'Okay', 'Good', 'Great'];

const moodColors = [
  Color(0xFFDC2626),
  Color(0xFFEA580C),
  Color(0xFFCA8A04),
  Color(0xFF65A30D),
  Color(0xFF16A34A),
];

extension LoopContext on BuildContext {
  /// The current day under the user's day-start setting. Rebuilds with it.
  DateTime get today => watch<LoopPrefsCubit>().state.todayAt(DateTime.now());

  List<Pause> get pauses => watch<CollectionCubit<Pause>>().state.items;

  Color get muted => colors.onSurfaceVariant;

  /// Lightens user-chosen colours so that text in them stays legible on dark.
  Color readable(Color color) => Theme.of(this).brightness == Brightness.dark
      ? Color.lerp(color, Colors.white, 0.4)!
      : color;

  void undoToast(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 5),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );

  /// Saves the changed habit, with a tap felt when it becomes done.
  void saveDay(Habit before, Habit after, DateTime day) {
    read<CollectionCubit<Habit>>().update(after);
    if (!before.isDone(day) &&
        after.isDone(day) &&
        read<LoopPrefsCubit>().state.haptics) {
      HapticFeedback.mediumImpact();
    }
  }
}

/// Rounded icon tile in the habit's colour.
class HabitBadge extends StatelessWidget {
  const HabitBadge({super.key, required this.habit, this.size = 44});

  final Habit habit;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Color(habit.color).withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(size * 0.34),
    ),
    child: Icon(
      habit.icon.data,
      size: size * 0.52,
      color: context.readable(Color(habit.color)),
    ),
  );
}

/// Multi-select chip with readable text in both states.
class ToggleChip extends StatelessWidget {
  const ToggleChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(
      label,
      style: TextStyle(
        color: selected ? context.colors.onPrimary : context.colors.onSurface,
      ),
    ),
    selected: selected,
    onSelected: (_) => onTap(),
  );
}

/// Small heading above a form field.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(label, style: context.text.titleSmall),
  );
}
