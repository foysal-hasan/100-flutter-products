import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../diary_context.dart';

class MoodPicker extends StatelessWidget {
  const MoodPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Mood? selected;

  /// Null when the current mood is tapped again.
  final ValueChanged<Mood?> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      for (final mood in Mood.values)
        Semantics(
          button: true,
          selected: mood == selected,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onSelected(mood == selected ? null : mood),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 58,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: mood == selected
                    ? moodColors[mood]!.withValues(alpha: 0.2)
                    : null,
              ),
              child: Column(
                children: [
                  Icon(
                    moodIcons[mood],
                    size: 30,
                    color: selected == null || mood == selected
                        ? moodColors[mood]
                        : context.colors.outline.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 2),
                  Text(mood.label, style: context.text.labelSmall),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
