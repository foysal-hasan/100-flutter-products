import 'package:simmer/core/core.dart';

import '../domain/clock.dart';

/// `Today`, `Tomorrow`, `Yesterday` or `Wed, 16 Dec`.
String dayLabel(DateTime d) =>
    switch (d.dateOnly.difference(Clock.now().dateOnly).inHours) {
      0 => 'Today',
      > 0 && <= 25 => 'Tomorrow',
      < 0 && >= -25 => 'Yesterday',
      _ => Fmt.weekday(d),
    };

/// Day label for the middle of a sentence.
String dayInText(DateTime d) {
  final label = dayLabel(d);
  return label.contains(',') ? label : label.toLowerCase();
}

/// `35 min` or `1 h 35`.
String durationLabel(int minutes) => minutes < 60
    ? '$minutes min'
    : minutes % 60 == 0
    ? '${minutes ~/ 60} h'
    : '${minutes ~/ 60} h ${minutes % 60}';

String countLabel(int count, String noun) =>
    '$count $noun${count == 1 ? '' : 's'}';
