import 'package:campnest/core/core.dart';

import '../../domain/site.dart';
import '../../domain/stay.dart';
import '../cubits/settings_cubit.dart';

/// Month grid for choosing check-in and check-out. Shows the price of a tent
/// pitch per night and greys out closed or full nights.
class StayCalendar extends StatefulWidget {
  const StayCalendar({
    super.key,
    required this.dates,
    required this.onChanged,
    this.site,
    this.occupied = const [],
  });

  final StayDates? dates;
  final ValueChanged<StayDates> onChanged;

  /// Without a site any future date can be chosen.
  final Campsite? site;
  final List<Occupancy> occupied;

  @override
  State<StayCalendar> createState() => _StayCalendarState();
}

class _StayCalendarState extends State<StayCalendar> {
  late DateTime _month = _first(widget.dates?.start ?? DateTime.now());

  /// Set after the first tap while waiting for the check-out day.
  DateTime? _pending;

  static DateTime _first(DateTime d) => DateTime(d.year, d.month);

  bool _available(DateTime day) {
    if (day.isBefore(DateTime.now().dateOnly)) return false;
    final site = widget.site;
    if (site == null) return true;
    return site.isOpen(day) &&
        takenPlots(widget.occupied, site.id, StayDates(day, 1)).length <
            Plot.count;
  }

  void _tap(DateTime day) {
    final pending = _pending;
    if (pending != null && day.isAfter(pending)) {
      final nights = (day.difference(pending).inHours / 24).round();
      setState(() => _pending = null);
      widget.onChanged(StayDates(pending, nights));
    } else if (_available(day)) {
      setState(() => _pending = day);
      widget.onChanged(StayDates(day, widget.site?.minNights ?? 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    final monday = context.watch<SettingsCubit>().state.weekStartsMonday;
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = monday ? _month.weekday - 1 : _month.weekday % 7;
    final now = DateTime.now();
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              onPressed: _month.isAfter(_first(now))
                  ? () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    )
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                Fmt.pattern('MMMM y', _month),
                textAlign: TextAlign.center,
                style: context.text.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: () => setState(
                () => _month = DateTime(_month.year, _month.month + 1),
              ),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  Fmt.pattern('EEEEE', DateTime(2026, 6, (monday ? 1 : 0) + i)),
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium?.copyWith(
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
              for (var i = row * 7; i < row * 7 + 7; i++)
                Expanded(
                  child: i < offset || i >= offset + days
                      ? const SizedBox(height: 50)
                      : _day(
                          DateTime(_month.year, _month.month, i - offset + 1),
                        ),
                ),
            ],
          ),
        const SizedBox(height: 4),
        Text(
          _pending != null
              ? 'Now tap check-out day'
              : widget.dates == null
              ? 'Tap your arrival day'
              : '${Fmt.weekday(widget.dates!.start)} to '
                    '${Fmt.weekday(widget.dates!.end)}, '
                    '${widget.dates!.nights} '
                    'night${widget.dates!.nights == 1 ? '' : 's'}',
          style: context.text.titleSmall?.copyWith(
            color: context.colors.primary,
          ),
        ),
      ],
    );
  }

  Widget _day(DateTime day) {
    final dates = widget.dates;
    final isEnd = dates != null && (day == dates.start || day == dates.end);
    final inside =
        dates != null && day.isAfter(dates.start) && day.isBefore(dates.end);
    final available = _available(day);
    final canEnd = _pending != null && day.isAfter(_pending!);
    final site = widget.site;
    final colors = context.colors;
    final ink = isEnd
        ? colors.onPrimary
        : colors.onSurface.withValues(alpha: available ? 1 : 0.3);
    return InkWell(
      key: ValueKey('day_${day.month}_${day.day}'),
      onTap: available || canEnd ? () => _tap(day) : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 46,
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: isEnd
              ? colors.primary
              : inside
              ? colors.primary.withValues(alpha: 0.14)
              : null,
          borderRadius: BorderRadius.circular(inside ? 0 : 12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: context.text.titleSmall?.copyWith(
                color: ink,
                decoration: available || isEnd
                    ? null
                    : TextDecoration.lineThrough,
              ),
            ),
            if (site != null && available)
              Text(
                '\$${(nightRate(site, const Plot(5), day) / 100).round()}',
                style: context.text.labelSmall?.copyWith(
                  fontSize: 10,
                  color: isEnd ? colors.onPrimary : colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
