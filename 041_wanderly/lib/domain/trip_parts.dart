import 'package:wanderly/core/core.dart';

enum ActivityKind { sight, food, transport, stay, shopping }

class Activity extends Equatable {
  const Activity({
    required this.id,
    required this.day,
    required this.minutes,
    required this.title,
    required this.kind,
    required this.cost,
    this.duration = 60,
    this.note = '',
    this.done = false,
  });

  final String id;

  /// Zero-based day of the trip.
  final int day;

  /// Start time in minutes after midnight.
  final int minutes;
  final int duration;
  final String title;
  final ActivityKind kind;

  /// Estimate in the trip currency.
  final double cost;
  final String note;
  final bool done;

  int get endMinutes => minutes + duration;

  /// Whether both happen on the same day at the same time.
  bool clashesWith(Activity other) =>
      other.id != id &&
      other.day == day &&
      minutes < other.endMinutes &&
      other.minutes < endMinutes;

  Activity copyWith({int? day, bool? done}) => Activity(
    id: id,
    day: day ?? this.day,
    minutes: minutes,
    duration: duration,
    title: title,
    kind: kind,
    cost: cost,
    note: note,
    done: done ?? this.done,
  );

  @override
  List<Object?> get props => [
    id,
    day,
    minutes,
    duration,
    title,
    kind,
    cost,
    note,
    done,
  ];
}

class PackingItem extends Equatable {
  const PackingItem({
    required this.id,
    required this.name,
    this.packed = false,
    this.group = 'Essentials',
  });

  final String id;
  final String name;
  final bool packed;
  final String group;

  @override
  List<Object?> get props => [id, name, packed, group];
}

class Traveller extends Equatable {
  const Traveller({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

class JournalEntry extends Equatable {
  const JournalEntry({
    required this.day,
    required this.text,
    required this.mood,
  });

  final int day;
  final String text;

  /// 1 (rough) to 5 (unforgettable).
  final int mood;

  @override
  List<Object?> get props => [day, text, mood];
}
