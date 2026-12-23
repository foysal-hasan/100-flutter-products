import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../../domain/viewing.dart';
import '../film_context.dart';
import '../pages/diary_page.dart';
import 'film_widgets.dart';

/// Month grid with a poster on every day a film was watched.
class DiaryCalendar extends StatefulWidget {
  const DiaryCalendar({super.key, required this.diary, required this.films});

  final Diary diary;
  final List<Film> films;

  @override
  State<DiaryCalendar> createState() => _DiaryCalendarState();
}

class _DiaryCalendarState extends State<DiaryCalendar> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _move(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final byId = {for (final f in widget.films) f.id: f};
    final mondayFirst = context.prefs.weekStartsOnMonday;
    final leading = mondayFirst ? _month.weekday - 1 : _month.weekday % 7;
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final now = DateTime.now();
    final isCurrent = _month.year == now.year && _month.month == now.month;
    final entries = widget.diary.entries
        .where((v) => v.on.year == _month.year && v.on.month == _month.month)
        .where((v) => byId.containsKey(v.filmId))
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                Fmt.pattern('MMMM y', _month),
                style: context.text.headlineSmall,
              ),
            ),
            IconButton(
              tooltip: 'Previous month',
              onPressed: () => _move(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: isCurrent ? null : () => _move(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  // 1 January 2024 was a Monday.
                  Fmt.pattern(
                    'EEEEE',
                    DateTime(2024, 1, (mondayFirst ? 1 : 0) + i),
                  ),
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2 / 3,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          children: [
            for (var i = 0; i < leading; i++) const SizedBox.shrink(),
            for (var day = 1; day <= days; day++)
              _DayCell(
                day: DateTime(_month.year, _month.month, day),
                films: [
                  for (final v in widget.diary.on(
                    DateTime(_month.year, _month.month, day),
                  ))
                    ?byId[v.filmId],
                ],
              ),
          ],
        ),
        SectionHeader(
          entries.isEmpty
              ? 'No films this month'
              : '${entries.length} this month',
        ),
        for (final v in entries)
          DiaryEntry(
            viewing: v,
            film: byId[v.filmId]!,
            isRewatch: widget.diary.isRewatch(v),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.films});

  final DateTime day;
  final List<Film> films;

  @override
  Widget build(BuildContext context) {
    final isToday = day.isSameDay(DateTime.now());
    if (films.isEmpty) {
      return Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(5),
          border: isToday ? Border.all(color: context.colors.primary) : null,
        ),
        child: Text(
          '${day.day}',
          style: context.text.labelMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Poster(films.first, radius: 5),
        if (films.length > 1)
          Align(
            alignment: Alignment.topRight,
            child: Container(
              margin: const EdgeInsets.all(3),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              color: context.colors.tertiary,
              child: Text(
                '${films.length}',
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onTertiary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
