import 'event.dart';
import 'recurrence.dart';

const _rfcDays = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

/// Writes [events] as an iCalendar document with floating local times.
String toIcs(EventCalendar calendar, List<CalendarEvent> events) => [
  'BEGIN:VCALENDAR',
  'VERSION:2.0',
  'PRODID:-//Calendo//EN',
  'X-WR-CALNAME:${_escape(calendar.name)}',
  for (final e in events) ...[
    'BEGIN:VEVENT',
    'UID:${e.id}@calendo.app',
    'SUMMARY:${_escape(e.title)}',
    if (e.allDay) ...[
      'DTSTART;VALUE=DATE:${_date(e.start)}',
      'DTEND;VALUE=DATE:${_date(e.end)}',
    ] else ...[
      'DTSTART:${_dateTime(e.start)}',
      'DTEND:${_dateTime(e.end)}',
    ],
    if (e.recurrence.repeats) 'RRULE:${_rule(e.recurrence)}',
    for (final day in e.excluded)
      if (e.allDay)
        'EXDATE;VALUE=DATE:${_date(day)}'
      else
        'EXDATE:${_date(day)}T${_dateTime(e.start).substring(9)}',
    if (e.location.isNotEmpty) 'LOCATION:${_escape(e.location)}',
    if (e.notes.isNotEmpty) 'DESCRIPTION:${_escape(e.notes)}',
    'END:VEVENT',
  ],
  'END:VCALENDAR',
].join('\r\n');

/// Reads the events of an iCalendar document into [calendarId]. Entries
/// without a valid start are skipped. UTC times become local; other time
/// zones are read as local time.
List<CalendarEvent> fromIcs(
  String source, {
  required String calendarId,
  required String Function() newId,
}) {
  final lines = source
      .replaceAll('\r\n', '\n')
      .replaceAll(RegExp(r'\n[ \t]'), '')
      .split('\n');
  final events = <CalendarEvent>[];
  Map<String, String>? fields;
  final excluded = <DateTime>[];
  for (final raw in lines) {
    final line = raw.trimRight();
    if (line == 'BEGIN:VEVENT') {
      fields = {};
      excluded.clear();
    } else if (line == 'END:VEVENT' && fields != null) {
      final event = _event(fields, [...excluded], calendarId, newId);
      if (event != null) events.add(event);
      fields = null;
    } else if (fields != null) {
      final colon = line.indexOf(':');
      if (colon < 0) continue;
      final name = line.substring(0, colon).split(';').first.toUpperCase();
      final value = line.substring(colon + 1);
      if (name == 'EXDATE') {
        excluded.addAll(value.split(',').map(_parse).nonNulls);
      } else {
        fields.putIfAbsent(name, () => value);
      }
    }
  }
  return events;
}

CalendarEvent? _event(
  Map<String, String> fields,
  List<DateTime> excluded,
  String calendarId,
  String Function() newId,
) {
  final rawStart = fields['DTSTART'] ?? '';
  final start = _parse(rawStart);
  if (start == null) return null;
  final allDay = !rawStart.contains('T');
  final fallback = allDay
      ? DateTime(start.year, start.month, start.day + 1)
      : start.add(const Duration(hours: 1));
  final end = _parse(fields['DTEND'] ?? '');
  final title = _unescape(fields['SUMMARY'] ?? '').trim();
  return CalendarEvent(
    id: newId(),
    title: title.isEmpty ? 'Untitled event' : title,
    calendarId: calendarId,
    start: start,
    end: end != null && end.isAfter(start) ? end : fallback,
    allDay: allDay,
    location: _unescape(fields['LOCATION'] ?? ''),
    notes: _unescape(fields['DESCRIPTION'] ?? ''),
    recurrence: _parseRule(fields['RRULE']),
    excluded: excluded,
  );
}

String _rule(Recurrence r) => [
  'FREQ=${r.frequency.name.toUpperCase()}',
  if (r.interval > 1) 'INTERVAL=${r.interval}',
  if (r.weekdays.isNotEmpty)
    'BYDAY=${(r.weekdays.toList()..sort()).map((d) => _rfcDays[d - 1]).join(',')}',
  if (r.until != null) 'UNTIL=${_date(r.until!)}T235959',
  if (r.count != null) 'COUNT=${r.count}',
].join(';');

Recurrence _parseRule(String? source) {
  if (source == null) return Recurrence.never;
  final parts = {
    for (final part in source.split(';'))
      if (part.split('=') case [final key, final value]) key: value,
  };
  final frequency = Frequency.values
      .asNameMap()[parts['FREQ']?.toLowerCase() ?? ''];
  if (frequency == null) return Recurrence.never;
  final interval = int.tryParse(parts['INTERVAL'] ?? '') ?? 1;
  final until = _parse(parts['UNTIL'] ?? '');
  return Recurrence(
    frequency: frequency,
    interval: interval < 1 ? 1 : interval,
    weekdays: frequency == Frequency.weekly
        ? {
            for (final day in (parts['BYDAY'] ?? '').split(','))
              if (_rfcDays.contains(day)) _rfcDays.indexOf(day) + 1,
          }
        : const {},
    until: until == null ? null : DateTime(until.year, until.month, until.day),
    count: int.tryParse(parts['COUNT'] ?? ''),
  );
}

String _two(int n) => n.toString().padLeft(2, '0');

String _date(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}${_two(d.month)}${_two(d.day)}';

String _dateTime(DateTime d) =>
    '${_date(d)}T${_two(d.hour)}${_two(d.minute)}00';

DateTime? _parse(String value) => DateTime.tryParse(value.trim())?.toLocal();

String _escape(String s) => s
    .replaceAll(r'\', r'\\')
    .replaceAll('\n', r'\n')
    .replaceAll(',', r'\,')
    .replaceAll(';', r'\;');

String _unescape(String s) => s.replaceAllMapped(
  RegExp(r'\\(.)'),
  (m) => m[1]!.toLowerCase() == 'n' ? '\n' : m[1]!,
);
