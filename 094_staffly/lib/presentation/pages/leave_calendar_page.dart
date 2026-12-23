import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/leave_rules.dart';
import '../cubits/people_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/person_bits.dart';
import '../widgets/styles.dart';

/// Month grid of approved leave with a list for the chosen day.
class LeaveCalendarPage extends StatefulWidget {
  const LeaveCalendarPage({super.key});

  @override
  State<LeaveCalendarPage> createState() => _LeaveCalendarPageState();
}

class _LeaveCalendarPageState extends State<LeaveCalendarPage> {
  late var _day = DateTime.now().dateOnly;
  var _department = 'Everyone';

  void _shift(int months) =>
      setState(() => _day = DateTime(_day.year, _day.month + months));

  @override
  Widget build(BuildContext context) {
    final people = context.employees
        .where((e) => _department == 'Everyone' || e.department == _department)
        .toList();
    final ids = {for (final e in people) e.id};
    final requests = context.leave
        .where((r) => ids.contains(r.employeeId))
        .toList();
    final away = awayOn(_day, requests);
    final holiday = context.holidays
        .where((h) => h.date.isSameDay(_day))
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Team calendar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          ChoiceChips<String>(
            values: const ['Everyone', ...departments],
            selected: _department,
            onSelected: (d) => setState(() => _department = d),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              IconButton(
                tooltip: 'Previous month',
                onPressed: () => _shift(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  Fmt.pattern('MMMM y', _day),
                  textAlign: TextAlign.center,
                  style: context.text.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: () => _shift(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _MonthGrid(
            month: DateTime(_day.year, _day.month),
            selected: _day,
            awayCount: (d) => awayOn(d, requests).length,
            isHoliday: (d) => context.holidays.any((h) => h.date.isSameDay(d)),
            onSelected: (d) => setState(() => _day = d),
          ),
          SectionHeader(Fmt.weekday(_day)),
          if (holiday != null) ...[
            Callout(
              holiday.name,
              icon: Icons.celebration_outlined,
              color: context.colors.tertiary,
            ),
            const SizedBox(height: 12),
          ],
          if (away.isEmpty)
            const AppCard(child: Text('Nobody is on leave.'))
          else
            RowGroup(
              children: [
                for (final e in people)
                  if (away[e.id] case final r?)
                    PersonTile(
                      e,
                      subtitle: '${r.type.label}, ${leaveRange(r)}',
                    ),
              ],
            ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.awayCount,
    required this.isHoliday,
    required this.onSelected,
  });

  final DateTime month;
  final DateTime selected;
  final int Function(DateTime day) awayCount;
  final bool Function(DateTime day) isHoliday;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final count = DateTime(month.year, month.month + 1, 0).day;
    final lead = month.weekday - 1;
    final weeks = ((count + lead) / 7).ceil();
    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Row(
            children: [
              for (final d in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    d,
                    textAlign: TextAlign.center,
                    style: context.text.labelMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var week = 0; week < weeks; week++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: () {
                      final number = week * 7 + column - lead + 1;
                      if (number < 1 || number > count) {
                        return const SizedBox(height: 46);
                      }
                      return _DayCell(
                        day: DateTime(month.year, month.month, number),
                        page: this,
                      );
                    }(),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.page});

  final DateTime day;
  final _MonthGrid page;

  @override
  Widget build(BuildContext context) {
    final isSelected = day == page.selected;
    final isToday = day.isSameDay(DateTime.now());
    final weekend = day.weekday > DateTime.friday;
    final away = page.awayCount(day);
    final holiday = page.isHoliday(day);
    final tone = isSelected
        ? context.colors.onPrimary
        : weekend || holiday
        ? context.colors.onSurfaceVariant
        : context.colors.onSurface;
    return Semantics(
      button: true,
      label: '${Fmt.weekday(day)}, $away away',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => page.onSelected(day),
        child: Container(
          height: 46,
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: isSelected
                ? context.colors.primary
                : holiday
                ? context.colors.tertiary.withValues(alpha: 0.16)
                : null,
            border: isToday && !isSelected
                ? Border.all(color: context.colors.primary)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              Text(
                '${day.day}',
                style: context.text.bodyMedium?.copyWith(
                  color: tone,
                  fontWeight: isToday ? FontWeight.w800 : null,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 2,
                children: [
                  for (var i = 0; i < (weekend ? 0 : away.clamp(0, 4)); i++)
                    CircleAvatar(
                      radius: 2.5,
                      backgroundColor: isSelected
                          ? tone
                          : const Color(0xFFF59E0B),
                    ),
                  const SizedBox(height: 5),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
