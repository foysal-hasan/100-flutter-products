import 'dart:math' as math;

import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../../domain/timeline.dart';
import '../calendar_context.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/event_detail_page.dart';
import '../pages/event_editor_page.dart';
import 'quick_add_sheet.dart';

const _hourHeight = 64.0;

/// Scrollable 24-hour grid. Tapping an empty hour starts a new event there.
class TimeGrid extends StatefulWidget {
  const TimeGrid({super.key, required this.days, required this.events});

  static const double gutter = 58;

  final List<DateTime> days;
  final List<CalendarEvent> events;

  @override
  State<TimeGrid> createState() => _TimeGridState();
}

class _TimeGridState extends State<TimeGrid> {
  late final _scroll = ScrollController(
    initialScrollOffset:
        math.max(0, context.read<PrefsCubit>().state.workStart - 0.4) *
        _hourHeight,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _create(DateTime day, double y) {
    final prefs = context.read<PrefsCubit>().state;
    final calendars = context.read<CollectionCubit<EventCalendar>>().items;
    final minutes = (y / _hourHeight * 2).floor().clamp(0, 47) * 30;
    final draft = blankEvent(
      day,
      calendars.firstOrNull?.id ?? '',
      prefs.defaultMinutes,
    ).at(DateTime(day.year, day.month, day.day, 0, minutes));
    context.push<void>(
      EventEditorPage(
        draft: draft.copyWith(reminders: [?prefs.defaultReminder]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final now = DateTime.now();
    return SingleChildScrollView(
      controller: _scroll,
      padding: const EdgeInsets.only(right: 8, bottom: 96),
      child: SizedBox(
        height: 24 * _hourHeight,
        child: Stack(
          children: [
            for (var hour = 1; hour < 24; hour++)
              Positioned(
                top: hour * _hourHeight - 8,
                left: 0,
                right: 0,
                child: Row(
                  children: [
                    SizedBox(
                      width: TimeGrid.gutter - 6,
                      child: Text(
                        prefs.use24h
                            ? '${hour.toString().padLeft(2, '0')}:00'
                            : Fmt.pattern(
                                'h a',
                                DateTime(2000, 1, 1, hour),
                              ).toLowerCase(),
                        textAlign: TextAlign.center,
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(height: 16)),
                  ],
                ),
              ),
            Positioned.fill(
              left: TimeGrid.gutter,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final day in widget.days)
                    Expanded(
                      child: _DayColumn(
                        day: day,
                        events: eventsOn(day, widget.events),
                        offHours: prefs.isWorkday(day)
                            ? null
                            : context.colors.onSurface.withValues(alpha: 0.03),
                        onTapAt: (y) => _create(day, y),
                      ),
                    ),
                ],
              ),
            ),
            if (widget.days.any((d) => d.isSameDay(now)))
              Positioned(
                top: (now.hour + now.minute / 60) * _hourHeight - 4,
                left: TimeGrid.gutter - 8,
                right: 0,
                child: IgnorePointer(
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: context.colors.error),
                      Expanded(
                        child: Container(
                          height: 1.5,
                          color: context.colors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    required this.day,
    required this.events,
    required this.onTapAt,
    this.offHours,
  });

  final DateTime day;
  final List<CalendarEvent> events;
  final ValueChanged<double> onTapAt;
  final Color? offHours;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapUp: (details) => onTapAt(details.localPosition.dy),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: offHours,
        border: Border(left: BorderSide(color: context.colors.outlineVariant)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            for (final placed in layoutDay(events))
              _positioned(placed, constraints.maxWidth),
          ],
        ),
      ),
    ),
  );

  Widget _positioned(PlacedEvent placed, double width) {
    final event = placed.event;
    final nextDay = addDays(day, 1);
    final from = event.start.isBefore(day) ? day : event.start;
    final to = event.end.isAfter(nextDay) ? nextDay : event.end;
    final top = (from.hour + from.minute / 60) * _hourHeight;
    final height = math.max(
      24.0,
      to.difference(from).inMinutes / 60 * _hourHeight,
    );
    final lane = (width - 2) / placed.lanes;
    return Positioned(
      top: top + 1,
      left: 2 + lane * placed.lane,
      width: lane - 2,
      height: height - 2,
      child: EventBlock(event: event, height: height - 2, width: lane - 2),
    );
  }
}

/// Coloured block of an event. Outlined while the invitation is unanswered.
class EventBlock extends StatelessWidget {
  const EventBlock({
    super.key,
    required this.event,
    required this.height,
    this.width = 200,
  });

  final CalendarEvent event;
  final double height;

  /// Narrow blocks shrink or drop their text.
  final double width;

  @override
  Widget build(BuildContext context) {
    final color = context.calendarColor(event.calendarId);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = Color.lerp(
      color,
      isDark ? Colors.white : Colors.black,
      isDark ? 0.6 : 0.45,
    );
    final outlined = event.response != Rsvp.accepted;
    final declined = event.response == Rsvp.declined;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Material(
        color: Color.alphaBlend(
          color.withValues(alpha: outlined ? 0.04 : 0.2),
          context.colors.surface,
        ),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: outlined ? BorderSide(color: color) : BorderSide.none,
        ),
        child: InkWell(
          onTap: () => context.push<void>(
            EventDetailPage(eventId: event.id, start: event.start),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: color, width: 3)),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(width < 60 ? 3 : 6, 3, 2, 0),
              child: width < 26
                  ? null
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Text(
                            event.title,
                            maxLines: math.max(1, height ~/ 16),
                            overflow: TextOverflow.ellipsis,
                            style: context.text.labelMedium?.copyWith(
                              color: ink,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                              fontSize: width < 60 ? 9 : null,
                              letterSpacing: 0,
                              decoration: declined
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                        if (height > 80 &&
                            width > 60 &&
                            event.location.isNotEmpty)
                          Text(
                            event.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.labelSmall?.copyWith(
                              color: ink,
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
