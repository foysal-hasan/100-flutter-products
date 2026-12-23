import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../../domain/writing_stats.dart';
import '../diary_context.dart';
import '../widgets/entry_tile.dart';
import '../widgets/year_grid.dart';
import 'entry_editor_page.dart';

/// Month calendar coloured by mood, or a whole year at once.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _day = DateTime.now().dateOnly;
  bool _year = false;

  bool get _canGoLater {
    final now = DateTime.now();
    return _year
        ? _day.year < now.year
        : DateTime(_day.year, _day.month) < DateTime(now.year, now.month);
  }

  /// Moves by a month or a year, keeping within the target month and today.
  void _shift(int direction) {
    final month = DateTime(
      _day.year + (_year ? direction : 0),
      _day.month + (_year ? 0 : direction),
    );
    final last = DateTime(month.year, month.month + 1, 0).day;
    final day = DateTime(month.year, month.month, _day.day.clamp(1, last));
    final today = DateTime.now().dateOnly;
    setState(() => _day = day.isAfter(today) ? today : day);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_year ? '${_day.year}' : Fmt.pattern('MMMM y', _day)),
      actions: [
        IconButton(
          tooltip: 'Earlier',
          onPressed: () => _shift(-1),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        IconButton(
          tooltip: 'Later',
          onPressed: _canGoLater ? () => _shift(1) : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
        IconButton(
          tooltip: _year ? 'Month view' : 'Year view',
          onPressed: () => setState(() => _year = !_year),
          icon: Icon(
            _year ? Icons.calendar_view_month_rounded : Icons.grid_on_rounded,
          ),
        ),
      ],
    ),
    body: CollectionView<DiaryEntry>(
      builder: (context, entries) {
        final own = entriesOn(_day, entries);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            if (_year)
              YearGrid(
                year: _day.year,
                entries: entries,
                onDay: (day) => setState(() {
                  _day = day;
                  _year = false;
                }),
              )
            else
              _MonthGrid(
                selected: _day,
                entries: entries,
                onDay: (day) => setState(() => _day = day),
              ),
            const SizedBox(height: 14),
            const _MoodLegend(),
            if (!_year) ...[
              Padding(
                padding: const EdgeInsets.only(top: 22),
                child: Text(
                  Fmt.pattern('EEEE, d MMMM', _day),
                  style: context.text.titleLarge,
                ),
              ),
              for (final e in own) EntryTile(entry: e),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => context.push<void>(EntryEditorPage(day: _day)),
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: Text(
                  own.isEmpty ? 'Write about this day' : 'Add another entry',
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}

extension on DateTime {
  bool operator <(DateTime other) => isBefore(other);
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.selected,
    required this.entries,
    required this.onDay,
  });

  final DateTime selected;
  final List<DiaryEntry> entries;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final weekStart = context.prefs.weekStart;
    final first = DateTime(selected.year, selected.month);
    final lead = (first.weekday - weekStart) % 7;
    final length = DateTime(selected.year, selected.month + 1, 0).day;
    final today = DateTime.now().dateOnly;
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  Fmt.pattern('EEE', DateTime(2024, 1, weekStart + i)),
                  textAlign: TextAlign.center,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        GridView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisExtent: 46,
          ),
          children: [
            for (var i = 0; i < lead; i++) const SizedBox(),
            for (var d = 1; d <= length; d++)
              _DayCell(
                day: DateTime(first.year, first.month, d),
                entries: entries,
                selected: d == selected.day,
                onTap: DateTime(first.year, first.month, d).isAfter(today)
                    ? null
                    : onDay,
              ),
          ],
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.entries,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final List<DiaryEntry> entries;
  final bool selected;
  final ValueChanged<DateTime>? onTap;

  @override
  Widget build(BuildContext context) {
    final own = entriesOn(day, entries);
    final mood = averageMood(own);
    final fill = own.isEmpty
        ? null
        : mood == null
        ? context.colors.outlineVariant
        : moodColor(mood);
    return Semantics(
      label: '${Fmt.date(day)}, ${countLabel(own.length, 'entry', 'entries')}',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap == null ? null : () => onTap!(day),
        child: Center(
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              border: selected
                  ? Border.all(color: context.colors.onSurface, width: 2)
                  : null,
            ),
            child: Text(
              '${day.day}',
              style: context.text.titleSmall?.copyWith(
                color: fill != null && mood != null
                    ? Colors.white
                    : onTap == null
                    ? context.colors.onSurface.withValues(alpha: 0.3)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MoodLegend extends StatelessWidget {
  const _MoodLegend();

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 14,
    runSpacing: 6,
    children: [
      for (final mood in Mood.values)
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            Icon(Icons.circle, size: 11, color: moodColors[mood]),
            Text(mood.label, style: context.text.bodySmall),
          ],
        ),
    ],
  );
}
