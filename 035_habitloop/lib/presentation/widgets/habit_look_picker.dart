import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import 'habit_visuals.dart';

/// Icon and colour of a habit.
class HabitLookPicker extends StatelessWidget {
  const HabitLookPicker({
    super.key,
    required this.icon,
    required this.color,
    required this.onIcon,
    required this.onColor,
  });

  static const colors = [
    0xFF16A34A,
    0xFF0D9488,
    0xFF0284C7,
    0xFF4F46E5,
    0xFF7C3AED,
    0xFFDB2777,
    0xFFDC2626,
    0xFFEA580C,
    0xFFD97706,
    0xFF64748B,
  ];

  final HabitIcon icon;
  final int color;
  final ValueChanged<HabitIcon> onIcon;
  final ValueChanged<int> onColor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const FieldLabel('Icon'),
      Wrap(
        spacing: Gap.sm,
        runSpacing: Gap.sm,
        children: [
          for (final option in HabitIcon.values)
            Semantics(
              button: true,
              selected: option == icon,
              label: option.name,
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onIcon(option),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: option == icon
                        ? Color(color)
                        : context.colors.outlineVariant.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    option.data,
                    size: 22,
                    color: option == icon ? Colors.white : context.muted,
                  ),
                ),
              ),
            ),
        ],
      ),
      const FieldLabel('Colour'),
      Wrap(
        spacing: 12,
        runSpacing: 10,
        children: [
          for (final option in {...colors, color})
            Semantics(
              button: true,
              selected: option == color,
              label: 'Colour',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => onColor(option),
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: Color(option),
                  child: option == color
                      ? const Icon(Icons.check_rounded, color: Colors.white)
                      : null,
                ),
              ),
            ),
        ],
      ),
    ],
  );
}
