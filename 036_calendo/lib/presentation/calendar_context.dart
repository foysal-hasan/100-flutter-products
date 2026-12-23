import 'package:calendo/core/core.dart';

import '../domain/calendar_prefs.dart';
import '../domain/contact.dart';
import '../domain/event.dart';
import '../domain/series.dart';
import '../domain/timeline.dart';
import 'cubits/prefs_cubit.dart';

/// Build-time lookups shared by the calendar views. All of them subscribe the
/// calling widget to changes.
extension CalendarContext on BuildContext {
  CalendarPrefs get prefs => watch<PrefsCubit>().state;

  String clock(DateTime time) => formatClock(time, use24h: prefs.use24h);

  /// `09:30 – 10:15`, `All day` or a multi-day range.
  String span(CalendarEvent event) {
    if (event.allDay) {
      return event.dayCount == 1
          ? 'All day'
          : '${Fmt.dayMonth(event.start)} – ${Fmt.dayMonth(event.lastDay)}';
    }
    return '${clock(event.start)} – ${clock(event.end)}';
  }

  /// Occurrences on visible calendars between [from] and [to].
  List<CalendarEvent> occurrences(DateTime from, DateTime to) {
    final hideDeclined = prefs.hideDeclined;
    final visible = visibleEvents(
      watch<CollectionCubit<CalendarEvent>>().state.items,
      watch<CollectionCubit<EventCalendar>>().state.items,
    );
    return occurrencesBetween(
      visible.where((e) => !hideDeclined || e.response != Rsvp.declined),
      from,
      to,
    );
  }

  Color calendarColor(String calendarId) {
    final calendar = watch<CollectionCubit<EventCalendar>>().byId(calendarId);
    return calendar == null ? colors.outline : Color(calendar.color);
  }

  String contactName(String id) =>
      watch<CollectionCubit<Contact>>().byId(id)?.name ?? 'Unknown guest';

  void undoable(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );
}

String formatClock(DateTime time, {required bool use24h}) =>
    use24h ? Fmt.time(time) : Fmt.pattern('h:mm a', time).toLowerCase();

DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

String minutesLabel(int minutes) {
  if (minutes < 60) return '$minutes min';
  if (minutes % 1440 == 0) {
    final days = minutes ~/ 1440;
    return days == 1 ? '1 day' : '$days days';
  }
  final rest = minutes % 60;
  return rest == 0 ? '${minutes ~/ 60} h' : '${minutes ~/ 60} h $rest min';
}

String relativeDay(DateTime day) => switch (daysBetween(DateTime.now(), day)) {
  0 => 'Today',
  1 => 'Tomorrow',
  -1 => 'Yesterday',
  _ => Fmt.pattern('EEEE', day),
};
