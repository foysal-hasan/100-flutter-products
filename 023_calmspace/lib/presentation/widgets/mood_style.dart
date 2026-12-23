import 'package:calmspace/core/core.dart';

import '../../domain/meditation.dart';
import '../../domain/wellbeing.dart';

IconData moodIcon(Mood mood) => switch (mood) {
  Mood.anxious => Icons.thunderstorm_outlined,
  Mood.tired => Icons.nights_stay_outlined,
  Mood.scattered => Icons.blur_on_rounded,
  Mood.low => Icons.water_drop_outlined,
  Mood.content => Icons.wb_sunny_outlined,
};

const _faces = [
  Icons.sentiment_very_dissatisfied_rounded,
  Icons.sentiment_dissatisfied_rounded,
  Icons.sentiment_neutral_rounded,
  Icons.sentiment_satisfied_rounded,
  Icons.sentiment_very_satisfied_rounded,
];

const _levelColors = [
  Color(0xFF6B7A99),
  Color(0xFF7E93B8),
  Color(0xFF9AA58A),
  Color(0xFFD9A561),
  Color(0xFFE3866B),
];

IconData levelIcon(int level) => _faces[level - 1];
Color levelColor(int level) => _levelColors[level - 1];

/// Five faces from heavy to light.
class LevelPicker extends StatelessWidget {
  const LevelPicker({super.key, required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var level = 1; level <= 5; level++)
        Expanded(
          child: InkResponse(
            radius: 36,
            onTap: () => onChanged(level),
            child: Semantics(
              button: true,
              selected: value == level,
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: value == level
                          ? levelColor(level)
                          : levelColor(level).withValues(alpha: 0.16),
                    ),
                    child: Icon(
                      levelIcon(level),
                      size: 28,
                      color: value == level ? Colors.white : levelColor(level),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    moodLevels[level - 1],
                    style: context.text.labelMedium?.copyWith(
                      fontWeight: value == level ? FontWeight.w700 : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
