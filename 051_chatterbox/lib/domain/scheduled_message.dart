import 'package:chatterbox/core/core.dart';

/// Text waiting to be sent to a chat.
class ScheduledMessage extends Entity {
  const ScheduledMessage({
    required this.id,
    required this.chatId,
    required this.text,
    required this.sendAt,
  });

  static const minimumLead = Duration(minutes: 1);
  static const maximumLead = Duration(days: 365);

  @override
  final String id;
  final String chatId;
  final String text;
  final DateTime sendAt;

  bool isDue(DateTime now) => !now.isBefore(sendAt);

  @override
  List<Object?> get props => [id, chatId, text, sendAt];
}

/// Explains why [sendAt] is not allowed, or null when it is.
String? validateSchedule(DateTime sendAt, DateTime now) {
  final lead = sendAt.difference(now);
  if (lead < ScheduledMessage.minimumLead) {
    return 'Pick a time at least a minute from now';
  }
  if (lead > ScheduledMessage.maximumLead) return 'Pick a date within a year';
  return null;
}

/// Quick choices offered in the scheduler, always in the future.
List<(String, DateTime)> schedulePresets(DateTime now) {
  final evening = DateTime(now.year, now.month, now.day, 19);
  final toMonday = (DateTime.monday - now.weekday + 7) % 7;
  return [
    ('In 1 hour', now.add(const Duration(hours: 1))),
    if (evening.difference(now) > const Duration(hours: 1))
      ('This evening', evening),
    ('Tomorrow morning', DateTime(now.year, now.month, now.day + 1, 9)),
    (
      'Monday morning',
      DateTime(
        now.year,
        now.month,
        now.day + (toMonday == 0 ? 7 : toMonday),
        9,
      ),
    ),
  ];
}
