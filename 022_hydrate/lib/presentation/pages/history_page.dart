import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../../domain/hydration_book.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/drop_calendar.dart';
import 'day_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('History')),
    body: CollectionView<Drink>(
      empty: const EmptyState(
        icon: Icons.calendar_month_rounded,
        title: 'No history yet',
        message: 'Each day you log fills a drop on the calendar.',
      ),
      builder: (context, _) {
        final now = DateTime.now();
        final book = context.watchBook();
        final unit = context.unit;
        final last = DateTime(_month.year, _month.month + 1, 0);
        final days = [
          for (var day = last.day; day >= 1; day--)
            if (!DateTime(_month.year, _month.month, day).isAfter(now) &&
                book.on(DateTime(_month.year, _month.month, day)).isNotEmpty)
              DateTime(_month.year, _month.month, day),
        ];
        final met = days.where(book.metOn).length;
        final average = days.isEmpty
            ? 0
            : days.fold<int>(0, (s, d) => s + book.totalOn(d)) ~/ days.length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            DropCalendar(
              month: _month,
              book: book,
              onMonth: (month) => setState(() => _month = month),
              onDay: (day) => context.push<void>(DayPage(day: day)),
            ),
            const SizedBox(height: Gap.md),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Goal days',
                    value: '$met of ${days.length}',
                  ),
                ),
                Expanded(
                  child: StatTile(label: 'Average', value: unit.large(average)),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Best streak',
                    value: '${book.bestStreak()} days',
                  ),
                ),
              ],
            ),
            SectionHeader(Fmt.pattern('MMMM', _month)),
            if (days.isEmpty)
              Text(
                'Nothing logged this month.',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            for (final day in days) _DayRow(day: day, book: book),
          ],
        );
      },
    ),
  );
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day, required this.book});

  final DateTime day;
  final HydrationBook book;

  @override
  Widget build(BuildContext context) {
    final unit = context.unit;
    final met = book.metOn(day);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => context.push<void>(DayPage(day: day)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              child: Text(
                day.isSameDay(DateTime.now())
                    ? 'Today'
                    : Fmt.pattern('EEE d', day),
                style: context.text.titleSmall,
              ),
            ),
            Expanded(
              child: LinearProgressIndicator(
                value: book.progressOn(day).clamp(0, 1),
                minHeight: 10,
                borderRadius: BorderRadius.circular(5),
                color: met
                    ? context.colors.primary
                    : context.colors.primary.withValues(alpha: 0.5),
                backgroundColor: context.colors.primary.withValues(alpha: 0.12),
              ),
            ),
            SizedBox(
              width: 66,
              child: Text(
                unit.large(book.totalOn(day)),
                textAlign: TextAlign.end,
                style: context.text.titleSmall,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              met
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 18,
              color: met
                  ? context.colors.primary
                  : context.colors.outlineVariant,
            ),
          ],
        ),
      ),
    );
  }
}
