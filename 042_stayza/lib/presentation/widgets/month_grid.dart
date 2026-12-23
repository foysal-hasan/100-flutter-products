import 'package:stayza/core/core.dart';

class WeekdayRow extends StatelessWidget {
  const WeekdayRow({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(
      children: [
        for (final day in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
          Expanded(
            child: Text(
              day,
              textAlign: TextAlign.center,
              style: context.text.labelMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    ),
  );
}

/// One calendar month, weeks starting on Monday.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.from,
    required this.to,
    required this.isBlocked,
    required this.onSelected,
  });

  final DateTime month;
  final DateTime? from;
  final DateTime? to;
  final bool Function(DateTime day) isBlocked;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final offset = DateTime(month.year, month.month).weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          child: Text(
            Fmt.pattern('MMMM y', month),
            style: context.text.titleMedium,
          ),
        ),
        for (var week = 0; week * 7 < offset + days; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: switch (week * 7 + i - offset + 1) {
                    final d when d < 1 || d > days => const SizedBox(),
                    final d => _Day(
                      day: DateTime(month.year, month.month, d),
                      from: from,
                      to: to,
                      isBlocked: isBlocked(
                        DateTime(month.year, month.month, d),
                      ),
                      onSelected: onSelected,
                    ),
                  },
                ),
            ],
          ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.from,
    required this.to,
    required this.isBlocked,
    required this.onSelected,
  });

  final DateTime day;
  final DateTime? from;
  final DateTime? to;
  final bool isBlocked;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final isEdge = day == from || day == to;
    final isInside =
        from != null && to != null && !day.isBefore(from!) && !day.isAfter(to!);
    final tint = context.colors.primary.withValues(alpha: 0.12);
    return Semantics(
      label: '${Fmt.date(day)}${isBlocked ? ', unavailable' : ''}',
      button: true,
      enabled: !isBlocked,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isBlocked ? null : () => onSelected(day),
        child: Container(
          height: 46,
          margin: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            color: isInside ? tint : null,
            borderRadius: BorderRadius.horizontal(
              left: Radius.circular(day == from ? 23 : 0),
              right: Radius.circular(day == to ? 23 : 0),
            ),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isEdge ? context.colors.primary : null,
            ),
            child: Text(
              '${day.day}',
              style: context.text.titleSmall?.copyWith(
                color: isEdge
                    ? context.colors.onPrimary
                    : isBlocked
                    ? context.colors.onSurfaceVariant.withValues(alpha: 0.45)
                    : null,
                decoration: isBlocked ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
