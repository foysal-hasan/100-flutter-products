import 'package:pulsefit/core/core.dart';

/// Monday-first month grid with highlighted days.
class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    super.key,
    required this.marked,
    required this.onSelected,
    this.selected,
  });

  final Set<DateTime> marked;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _move(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = _month.weekday - 1;
    final count = widget.marked
        .where((d) => d.year == _month.year && d.month == _month.month)
        .length;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Previous month',
                onPressed: () => _move(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  '${Fmt.pattern('MMMM y', _month)} · $count',
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: _month.isBefore(DateTime(now.year, now.month))
                    ? () => _move(1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Row(
            children: [
              for (final letter in 'MTWTFSS'.split(''))
                Expanded(
                  child: Text(
                    letter,
                    textAlign: TextAlign.center,
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var row = 0; row * 7 < offset + days; row++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: _cell(context, row * 7 + column - offset + 1, days),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, int number, int days) {
    if (number < 1 || number > days) return const SizedBox(height: 38);
    final day = DateTime(_month.year, _month.month, number);
    final marked = widget.marked.contains(day);
    final selected = widget.selected == day;
    return SizedBox(
      height: 38,
      child: Center(
        child: InkResponse(
          onTap: marked ? () => widget.onSelected(day) : null,
          radius: 20,
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: marked
                  ? context.colors.primary.withValues(alpha: selected ? 1 : 0.2)
                  : null,
              border: day.isSameDay(DateTime.now())
                  ? Border.all(color: context.colors.primary, width: 1.5)
                  : null,
            ),
            child: Text(
              '$number',
              style: context.text.bodySmall?.copyWith(
                fontWeight: marked ? FontWeight.w700 : null,
                color: selected
                    ? context.colors.onPrimary
                    : marked
                    ? context.colors.primary
                    : context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
