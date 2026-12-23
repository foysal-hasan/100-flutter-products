import 'package:pollster/core/core.dart';

/// The last seven days, filled when the user voted.
class StreakStrip extends StatelessWidget {
  const StreakStrip({
    super.key,
    required this.streak,
    required this.days,
    required this.today,
  });

  final int streak;
  final Set<DateTime> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.local_fire_department_rounded,
              color: Color(0xFFEA580C),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                streak == 0
                    ? 'Vote today to start a streak'
                    : streak == 1
                    ? '1 day streak'
                    : '$streak day streak',
                style: context.text.titleMedium,
              ),
            ),
            if (!days.contains(today.dateOnly) && streak > 0)
              Text('Vote today to keep it', style: context.text.bodySmall),
          ],
        ),
        const SizedBox(height: Gap.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 6; i >= 0; i--)
              _Day(
                day: DateTime(today.year, today.month, today.day - i),
                isFilled: days.contains(
                  DateTime(today.year, today.month, today.day - i),
                ),
                isToday: i == 0,
              ),
          ],
        ),
      ],
    ),
  );
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.isFilled,
    required this.isToday,
  });

  final DateTime day;
  final bool isFilled;
  final bool isToday;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isFilled ? const Color(0xFFEA580C) : null,
          border: Border.all(
            width: isToday ? 2 : 1,
            color: isFilled || isToday
                ? const Color(0xFFEA580C)
                : context.colors.outlineVariant,
          ),
        ),
        child: isFilled
            ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
            : null,
      ),
      const SizedBox(height: 4),
      Text(
        Fmt.pattern('E', day).substring(0, 1),
        style: context.text.labelSmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}
