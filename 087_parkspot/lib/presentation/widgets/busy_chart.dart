import 'package:parkspot/core/core.dart';

/// Typical occupancy by hour with the current hour highlighted.
class BusyChart extends StatelessWidget {
  const BusyChart({super.key, required this.percentages, required this.hour});

  final List<int> percentages;
  final int hour;

  static String _describe(int percent) => switch (percent) {
    >= 85 => 'Usually almost full at this hour',
    >= 55 => 'Usually fairly busy at this hour',
    _ => 'Usually plenty of space at this hour',
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        _describe(percentages[hour]),
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 84,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 3,
          children: [
            for (final (i, percent) in percentages.indexed)
              Expanded(
                child: Semantics(
                  label: '$i:00, $percent percent full',
                  child: Container(
                    height: 6 + percent * 0.78,
                    decoration: BoxDecoration(
                      color: context.colors.primary.withValues(
                        alpha: i == hour ? 1 : 0.24,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 6),
      Row(
        children: [
          for (final label in const ['00:00', '06:00', '12:00', '18:00'])
            Expanded(
              child: Text(
                label,
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    ],
  );
}
