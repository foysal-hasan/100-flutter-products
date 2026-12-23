import 'recurrence.dart';

/// Structured result of a typed sentence.
class QuickEvent {
  const QuickEvent({
    required this.title,
    required this.start,
    required this.end,
    required this.allDay,
    required this.location,
    required this.recurrence,
  });

  final String title;
  final DateTime start;
  final DateTime end;
  final bool allDay;
  final String location;
  final Recurrence recurrence;
}

const _days = 'monday|tuesday|wednesday|thursday|friday|saturday|sunday';
const _shortDays = 'mon|tues|tue|wed|thurs|thu|fri|sat|sun';
const _months = 'jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec';
const _time = r'(\d{1,2})(?:[:.](\d{2}))?\s*(am|pm)?';

/// Reads sentences such as `Lunch with Imani tomorrow 1pm at Fern & Fig` or
/// `Standup every weekday 9:15 for 15 min`. Without a time the event is
/// all-day; a day already past this week or year means the next one.
QuickEvent parseQuickEvent(
  String input,
  DateTime now, {
  int defaultMinutes = 60,
}) {
  final text = _Cursor(input.trim().replaceAll(RegExp(r'\s+'), ' '));
  var day = DateTime(now.year, now.month, now.day);
  var hasDay = false;
  var rule = Recurrence.never;

  DateTime upcoming(int weekday, {bool skipThisWeek = false}) {
    final ahead = (weekday - now.weekday) % 7;
    final offset = skipThisWeek && ahead == 0 ? 7 : ahead;
    return DateTime(now.year, now.month, now.day + offset);
  }

  if (text.take(r'\bevery (weekday|day|week|month|year)\b') case final m?) {
    rule = switch (m[1]!.toLowerCase()) {
      'weekday' => const Recurrence(
        frequency: Frequency.weekly,
        weekdays: {1, 2, 3, 4, 5},
      ),
      'day' => const Recurrence(frequency: Frequency.daily),
      'week' => const Recurrence(frequency: Frequency.weekly),
      'month' => const Recurrence(frequency: Frequency.monthly),
      _ => const Recurrence(frequency: Frequency.yearly),
    };
  } else if (text.take('\\bevery ($_days|$_shortDays)\\b') case final m?) {
    final weekday = _weekday(m[1]!);
    rule = Recurrence(frequency: Frequency.weekly, weekdays: {weekday});
    day = upcoming(weekday);
    hasDay = true;
  }

  if (text.take(r'\b(today|tonight|tomorrow)\b') case final m?) {
    if (m[1]!.toLowerCase() == 'tomorrow') {
      day = DateTime(now.year, now.month, now.day + 1);
    }
    hasDay = true;
  } else if (text.take(r'\bin (\d{1,3}) (day|week)s?\b') case final m?) {
    final amount = int.parse(m[1]!) * (m[2]!.toLowerCase() == 'week' ? 7 : 1);
    day = DateTime(now.year, now.month, now.day + amount);
    hasDay = true;
  } else if (text.take('\\b(?:on )?(\\d{1,2}) ($_months)[a-z]*\\b')
      case final m?) {
    final month = _months.split('|').indexOf(m[2]!.toLowerCase()) + 1;
    final date = DateTime(now.year, month, int.parse(m[1]!));
    day = date.isBefore(day)
        ? DateTime(now.year + 1, month, int.parse(m[1]!))
        : date;
    hasDay = true;
  } else if (text.take('\\b(?:on |this )?(next )?($_days|$_shortDays)\\b')
      case final m?) {
    day = upcoming(_weekday(m[2]!), skipThisWeek: m[1] != null);
    hasDay = true;
  }

  int? minutes;
  if (text.take(
        r'\bfor (\d+(?:\.\d+)?)\s*(minutes|mins|min|m|hours|hour|hrs|h)\b',
      )
      case final m?) {
    final amount = double.parse(m[1]!);
    minutes = (m[2]!.toLowerCase().startsWith('h') ? amount * 60 : amount)
        .round()
        .clamp(5, 24 * 60);
  }

  int? from;
  if (text.take('\\b(?:at |from )?$_time\\s*(?:-|–|to)\\s*$_time\\b')
      case final m?) {
    final end = _minuteOfDay(m[4]!, m[5], m[6]);
    var begin = _minuteOfDay(m[1]!, m[2], m[3] ?? m[6]);
    if (begin != null && end != null) {
      // "11-1pm" starts in the morning.
      if (m[3] == null && begin >= end) begin -= 12 * 60;
      if (begin >= 0) {
        from = begin;
        minutes = end > begin ? end - begin : end + 24 * 60 - begin;
      }
    }
  } else if (text.take(r'\b(?:at )?(noon|midday)\b') != null) {
    from = 12 * 60;
  } else if (text.take(
        r'\b(?:at )?(\d{1,2})(?:[:.](\d{2}))?\s*(am|pm)\b|\b(?:at )?(\d{1,2})[:.](\d{2})\b|\bat (\d{1,2})\b(?! [a-z])',
      )
      case final m?) {
    from = _minuteOfDay(m[1] ?? m[4] ?? m[6]!, m[2] ?? m[5], m[3]);
  }

  var location = '';
  if (text.take(r'(?:\bat|@) ?(\S.*)$') case final m?) location = m[1]!.trim();

  final allDay = from == null && minutes == null;
  if (from == null && minutes != null) from = 9 * 60;
  var start = allDay ? day : DateTime(day.year, day.month, day.day, 0, from!);
  if (!hasDay && !allDay && start.isBefore(now)) {
    start = DateTime(start.year, start.month, start.day + 1, 0, from!);
  }
  if (rule.repeats) start = rule.starts(start).first;
  return QuickEvent(
    title: text.rest,
    start: start,
    end: allDay
        ? DateTime(start.year, start.month, start.day + 1)
        : start.add(Duration(minutes: minutes ?? defaultMinutes)),
    allDay: allDay,
    location: location,
    recurrence: rule,
  );
}

int _weekday(String name) =>
    [
      'mo',
      'tu',
      'we',
      'th',
      'fr',
      'sa',
      'su',
    ].indexOf(name.toLowerCase().substring(0, 2)) +
    1;

int? _minuteOfDay(String hour, String? minute, String? half) {
  var h = int.parse(hour);
  final m = int.parse(minute ?? '0');
  final suffix = half?.toLowerCase();
  if (m > 59 || h > 23 || (suffix != null && (h < 1 || h > 12))) return null;
  if (suffix == 'pm' && h < 12) h += 12;
  if (suffix == 'am' && h == 12) h = 0;
  return h * 60 + m;
}

/// Removes recognised phrases so that what remains is the title.
class _Cursor {
  _Cursor(this._text);

  String _text;

  String get rest {
    final text = _text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }

  RegExpMatch? take(String pattern) {
    final match = RegExp(pattern, caseSensitive: false).firstMatch(_text);
    if (match != null) _text = _text.replaceRange(match.start, match.end, ' ');
    return match;
  }
}
