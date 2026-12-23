import 'package:wanderly/core/core.dart';

import 'trip_parts.dart';

export 'trip_parts.dart';

enum TripPhase { upcoming, current, past }

class Trip extends Entity {
  const Trip({
    required this.id,
    required this.title,
    required this.place,
    required this.start,
    required this.days,
    required this.budget,
    required this.color,
    this.style = 'City',
    this.currency = 'USD',
    this.destinationId,
    this.activities = const [],
    this.packing = const [],
    this.companions = const [],
    this.journal = const [],
  });

  /// Traveller id of the signed-in user.
  static const me = 'me';

  static const maxDays = 30;

  @override
  final String id;
  final String title;
  final String place;
  final DateTime start;
  final int days;
  final double budget;
  final int color;
  final String style;
  final String currency;
  final String? destinationId;
  final List<Activity> activities;
  final List<PackingItem> packing;

  /// Everyone except the signed-in user.
  final List<Traveller> companions;
  final List<JournalEntry> journal;

  DateTime get end => dateOf(days - 1);
  DateTime dateOf(int day) =>
      DateTime(start.year, start.month, start.day + day);

  /// Zero-based day of [date], or null outside the trip.
  int? dayOf(DateTime date) {
    final day = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
    return day < 0 || day >= days ? null : day;
  }

  String get country => place.split(',').last.trim();

  double get planned => activities.fold(0, (sum, a) => sum + a.cost);
  double get remaining => budget - planned;
  double get budgetUsed => budget <= 0 ? 0 : planned / budget;
  int get packedCount => packing.where((p) => p.packed).length;
  double get packedRatio => packing.isEmpty ? 0 : packedCount / packing.length;

  List<String> get travellerIds => [me, for (final c in companions) c.id];

  bool isPast(DateTime now) => end.isBefore(now.dateOnly);

  TripPhase phase(DateTime now) => isPast(now)
      ? TripPhase.past
      : start.dateOnly.isAfter(now.dateOnly)
      ? TripPhase.upcoming
      : TripPhase.current;

  /// Calendar days until departure, unaffected by daylight saving.
  int daysUntil(DateTime now) => DateTime.utc(
    start.year,
    start.month,
    start.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  /// Activities of [day] in start-time order.
  List<Activity> agenda(int day) =>
      activities.where((a) => a.day == day).toList()
        ..sort((a, b) => a.minutes.compareTo(b.minutes));

  Set<String> get clashingIds => {
    for (final a in activities)
      if (activities.any(a.clashesWith)) a.id,
  };

  double costOf(ActivityKind kind) =>
      activities.where((a) => a.kind == kind).fold(0, (sum, a) => sum + a.cost);

  Trip copyWith({
    String? title,
    String? place,
    DateTime? start,
    int? days,
    List<Activity>? activities,
    List<PackingItem>? packing,
    List<Traveller>? companions,
    List<JournalEntry>? journal,
    double? budget,
    String? style,
  }) => Trip(
    id: id,
    title: title ?? this.title,
    place: place ?? this.place,
    start: start ?? this.start,
    days: days ?? this.days,
    budget: budget ?? this.budget,
    color: color,
    style: style ?? this.style,
    currency: currency,
    destinationId: destinationId,
    activities: activities ?? this.activities,
    packing: packing ?? this.packing,
    companions: companions ?? this.companions,
    journal: journal ?? this.journal,
  );

  /// Activities that a trip of only [days] days would no longer cover.
  int activitiesBeyond(int days) =>
      activities.where((a) => a.day >= days).length;

  /// Changes the trip length. Activities past the new end move to the last day
  /// and journal entries past it are dropped.
  Trip resized(int days) => copyWith(
    days: days,
    activities: [
      for (final a in activities) a.day >= days ? a.copyWith(day: days - 1) : a,
    ],
    journal: journal.where((j) => j.day < days).toList(),
  );

  /// A fresh plan with the same itinerary: nothing is done, packed or noted.
  Trip duplicate({required String id, required DateTime start}) => Trip(
    id: id,
    title: '$title (copy)',
    place: place,
    start: start,
    days: days,
    budget: budget,
    color: color,
    style: style,
    currency: currency,
    destinationId: destinationId,
    companions: companions,
    activities: [
      for (final (i, a) in activities.indexed)
        Activity(
          id: '$id-a$i',
          day: a.day,
          minutes: a.minutes,
          duration: a.duration,
          title: a.title,
          kind: a.kind,
          cost: a.cost,
          note: a.note,
        ),
    ],
    packing: [
      for (final (i, p) in packing.indexed)
        PackingItem(id: '$id-p$i', name: p.name, group: p.group),
    ],
  );

  Trip withActivity(Activity activity) {
    final isNew = activities.every((a) => a.id != activity.id);
    return copyWith(
      activities: isNew
          ? [...activities, activity]
          : [for (final a in activities) a.id == activity.id ? activity : a],
    );
  }

  Trip withoutActivity(String id) =>
      copyWith(activities: activities.where((a) => a.id != id).toList());

  Trip togglePacked(String itemId) => copyWith(
    packing: [
      for (final p in packing)
        p.id == itemId
            ? PackingItem(
                id: p.id,
                name: p.name,
                packed: !p.packed,
                group: p.group,
              )
            : p,
    ],
  );

  /// Replaces the journal entry of [JournalEntry.day]; blank text removes it.
  Trip withJournal(JournalEntry entry) => copyWith(
    journal: [
      ...journal.where((j) => j.day != entry.day),
      if (entry.text.trim().isNotEmpty) entry,
    ]..sort((a, b) => a.day.compareTo(b.day)),
  );

  @override
  List<Object?> get props => [
    id,
    title,
    place,
    start,
    days,
    budget,
    color,
    style,
    currency,
    destinationId,
    activities,
    packing,
    companions,
    journal,
  ];
}
