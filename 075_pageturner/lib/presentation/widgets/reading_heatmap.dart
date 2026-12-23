import 'package:pageturner/core/core.dart';

import '../../domain/habit.dart';

/// Twelve weeks of reading, one column per week, Monday on top.
class ReadingHeatmap extends StatefulWidget {
  const ReadingHeatmap({super.key, required this.days, required this.goal});

  final List<ReadingDay> days;
  final int goal;

  @override
  State<ReadingHeatmap> createState() => _ReadingHeatmapState();
}

class _ReadingHeatmapState extends State<ReadingHeatmap> {
  static const _weeks = 12;

  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
    final selected = _selected ?? now.dateOnly;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 4,
          children: [
            for (var week = _weeks - 1; week >= 0; week--)
              Expanded(
                child: Column(
                  spacing: 4,
                  children: [
                    for (var day = 0; day < 7; day++)
                      _cell(
                        DateTime(
                          monday.year,
                          monday.month,
                          monday.day - week * 7 + day,
                        ),
                        now,
                        selected,
                      ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: Gap.md),
        Text(
          '${Fmt.weekday(selected)}: '
          '${minutesOn(widget.days, selected).round()} minutes',
          style: context.text.bodyMedium,
        ),
      ],
    );
  }

  Widget _cell(DateTime day, DateTime now, DateTime selected) {
    if (day.isAfter(now)) {
      return const AspectRatio(aspectRatio: 1, child: SizedBox.shrink());
    }
    final minutes = minutesOn(widget.days, day);
    final level = minutes == 0
        ? 0.0
        : (.25 + minutes / widget.goal * .6).clamp(.25, 1.0);
    return AspectRatio(
      aspectRatio: 1,
      child: GestureDetector(
        onTap: () => setState(() => _selected = day),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            color: level == 0
                ? context.colors.outlineVariant.withValues(alpha: .6)
                : context.colors.tertiary.withValues(alpha: level),
            border: day == selected
                ? Border.all(color: context.colors.onSurface, width: 2)
                : null,
          ),
        ),
      ),
    );
  }
}
