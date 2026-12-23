import 'money.dart';

enum ReminderTone {
  friendly('Friendly'),
  short('Short and clear');

  const ReminderTone(this.label);

  final String label;
}

/// Text the user can send to someone who owes them money.
String reminderText({
  required String name,
  required Map<Currency, int> owed,
  required List<String> groups,
  required ReminderTone tone,
}) {
  final amounts = [
    for (final MapEntry(:key, :value) in owed.entries)
      if (value > 0) key.format(value),
  ].join(' and ');
  final place = groups.join(' and ');
  return switch (tone) {
    ReminderTone.friendly =>
      'Hi $name! Quick one: you still have $amounts open with me from '
          '$place. No rush, whenever it suits you. Thanks!',
    ReminderTone.short =>
      'Hi $name, $amounts from $place is still open. '
          'Could you send it this week? Thanks.',
  };
}

/// One reminder per person and day keeps friendships intact.
bool canRemind(DateTime? last, DateTime now) =>
    last == null || now.difference(last) >= const Duration(hours: 24);
