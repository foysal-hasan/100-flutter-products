import 'package:coinwise/core/core.dart';

import '../books_context.dart';
import '../widgets/entry_tile.dart';
import '../widgets/period_switcher.dart';

/// Daily spending as a month heatmap. Tap a day to list its entries.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    final prefs = context.watchPreferences();
    final period = context.watchPeriod();
    final now = DateTime.now();
    final ledger = books.ledger.within(period);
    final spend = ledger.dailySpend;
    final elapsed = period.elapsedDays(now);
    final quiet = elapsed - spend.keys.where((d) => !d.isAfter(now)).length;
    final peak = spend.values.fold<double>(0, (m, v) => v > m ? v : m);
    final day = _selected != null && period.contains(_selected!)
        ? _selected!
        : period.contains(now)
        ? now.dateOnly
        : DateTime(period.end.year, period.end.month, period.end.day - 1);
    final entries = ledger.where((e) => e.date.isSameDay(day)).latest;
    return Scaffold(
      appBar: AppBar(title: const Text('Spending calendar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const PeriodSwitcher(),
          const SizedBox(height: Gap.sm),
          Row(
            children: [
              for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    d,
                    textAlign: TextAlign.center,
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          GridView.count(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 1; i < period.start.weekday; i++) const SizedBox(),
              for (var i = 0; i < period.days; i++)
                _DayCell(
                  day: DateTime(
                    period.start.year,
                    period.start.month,
                    period.start.day + i,
                  ),
                  spend: spend,
                  peak: peak,
                  selected: day,
                  onTap: (d) => setState(() => _selected = d),
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Daily average',
                  value: prefs.money(
                    elapsed == 0 ? 0 : ledger.expense / elapsed,
                    whole: true,
                  ),
                ),
              ),
              Expanded(
                child: StatTile(label: 'No spend', value: '$quiet days'),
              ),
              Expanded(
                child: StatTile(
                  label: 'Highest day',
                  value: prefs.money(peak, whole: true),
                ),
              ),
            ],
          ),
          SectionHeader(Fmt.pattern('EEEE, d MMMM', day)),
          if (entries.isEmpty)
            Text(
              day.isAfter(now)
                  ? 'This day is still ahead.'
                  : 'Nothing recorded. A no-spend day.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          for (final e in entries) EntryTile(e, books: books),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.spend,
    required this.peak,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final Map<DateTime, double> spend;
  final double peak;
  final DateTime selected;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final value = spend[day] ?? 0;
    final isFuture = day.isAfter(DateTime.now());
    // The curve keeps small days visible next to rent day.
    final strength = peak <= 0 ? 0.0 : (value / peak).clamp(0.0, 1.0);
    final alpha = value == 0 ? 0.05 : 0.18 + 0.6 * (strength * (2 - strength));
    return Semantics(
      button: true,
      label: '${Fmt.dayMonth(day)}, ${context.watchPreferences().money(value)}',
      child: Material(
        color: context.colors.primary.withValues(alpha: isFuture ? 0 : alpha),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: day.isSameDay(selected)
              ? BorderSide(color: context.colors.onSurface, width: 2)
              : isFuture
              ? BorderSide(color: context.colors.outlineVariant)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onTap(day),
          child: Center(
            child: Text(
              '${day.day}',
              style: context.text.labelLarge?.copyWith(
                color: isFuture
                    ? context.colors.onSurfaceVariant
                    : alpha > 0.55
                    ? context.colors.onPrimary
                    : context.colors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
