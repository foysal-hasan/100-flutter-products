import 'package:volunteerly/core/core.dart';

import 'opportunity.dart';

enum DayPart {
  morning('Morning'),
  afternoon('Afternoon'),
  evening('Evening');

  const DayPart(this.label);

  final String label;

  static DayPart of(DateTime time) => time.hour < 12
      ? morning
      : time.hour < 17
      ? afternoon
      : evening;
}

/// A free slot in the user's week. [weekday] is 1 for Monday.
typedef Slot = ({int weekday, DayPart part});

/// What the user can offer. There is one record per account.
class VolunteerProfile extends Entity {
  const VolunteerProfile({
    this.skills = const {},
    this.causes = const {},
    this.slots = const {},
    this.maxDistanceKm = 15,
  });

  @override
  String get id => 'me';

  final Set<Skill> skills;
  final Set<Cause> causes;
  final Set<Slot> slots;
  final double maxDistanceKm;

  bool get isEmpty => skills.isEmpty && causes.isEmpty && slots.isEmpty;

  bool isFree(Shift shift) => slots.contains((
    weekday: shift.start.weekday,
    part: DayPart.of(shift.start),
  ));

  VolunteerProfile copyWith({
    Set<Skill>? skills,
    Set<Cause>? causes,
    Set<Slot>? slots,
    double? maxDistanceKm,
  }) => VolunteerProfile(
    skills: skills ?? this.skills,
    causes: causes ?? this.causes,
    slots: slots ?? this.slots,
    maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
  );

  @override
  List<Object?> get props => [skills, causes, slots, maxDistanceKm];
}

class Match {
  const Match(this.score, this.reasons);

  /// 0 to 100.
  final int score;
  final List<String> reasons;
}

/// How well [opportunity] suits [profile]: cause 35, skills 25, free time 25
/// and distance 15 points. Jobs without skill needs get the skill points.
Match matchFor(
  Opportunity opportunity,
  VolunteerProfile profile,
  DateTime now,
) {
  var score = 0;
  final reasons = <String>[];
  if (profile.causes.contains(opportunity.cause)) {
    score += 35;
    reasons.add('You care about ${opportunity.cause.label.toLowerCase()}');
  }
  if (opportunity.skills.isEmpty) {
    score += 25;
  } else {
    final shared = opportunity.skills.where(profile.skills.contains).toList();
    score += (25 * shared.length / opportunity.skills.length).round();
    if (shared.isNotEmpty) {
      reasons.add('Uses your skill: ${shared.first.label.toLowerCase()}');
    }
  }
  final fitting = opportunity.upcoming(now).where(profile.isFree).firstOrNull;
  if (fitting != null) {
    score += 25;
    reasons.add(
      'You are free on ${Fmt.pattern('EEEE', fitting.start)} ${DayPart.of(fitting.start).label.toLowerCase()}',
    );
  }
  if (opportunity.distanceKm <= profile.maxDistanceKm) {
    score += 15;
    if (opportunity.distanceKm <= 3) reasons.add('Close to you');
  }
  return Match(score, reasons);
}

enum OpportunitySort {
  match('Best match'),
  soonest('Soonest'),
  nearest('Nearest'),
  mostNeeded('Most needed');

  const OpportunitySort(this.label);

  final String label;
}

class OpportunityQuery {
  const OpportunityQuery({
    this.text = '',
    this.cause,
    this.maxDistanceKm,
    this.weekendOnly = false,
    this.openOnly = false,
    this.savedOnly = false,
  });

  final String text;
  final Cause? cause;
  final double? maxDistanceKm;
  final bool weekendOnly;

  /// Hides opportunities whose shifts are all full.
  final bool openOnly;
  final bool savedOnly;

  int get filterCount => [
    maxDistanceKm != null,
    weekendOnly,
    openOnly,
    savedOnly,
  ].where((on) => on).length;

  bool matches(Opportunity o, String group, DateTime now) {
    final shifts = o.upcoming(now);
    if (shifts.isEmpty) return false;
    final haystack = '${o.title} $group ${o.place} ${o.about}'.toLowerCase();
    return text.toLowerCase().split(RegExp(r'\s+')).every(haystack.contains) &&
        (cause == null || o.cause == cause) &&
        (maxDistanceKm == null || o.distanceKm <= maxDistanceKm!) &&
        (!savedOnly || o.saved) &&
        (!openOnly || shifts.any((s) => s.free > 0)) &&
        (!weekendOnly ||
            shifts.any((s) => s.start.weekday >= DateTime.saturday));
  }
}

List<Opportunity> sortOpportunities(
  Iterable<Opportunity> items,
  OpportunitySort sort,
  VolunteerProfile profile,
  DateTime now,
) {
  final list = items.toList();
  DateTime first(Opportunity o) =>
      o.upcoming(now).firstOrNull?.start ?? DateTime(9999);
  double emptiness(Opportunity o) {
    final shifts = o.upcoming(now);
    final capacity = shifts.fold(0, (sum, s) => sum + s.capacity);
    return capacity == 0
        ? 0
        : shifts.fold(0, (sum, s) => sum + s.free) / capacity;
  }

  return list..sort((a, b) {
    final order = switch (sort) {
      OpportunitySort.match => matchFor(
        b,
        profile,
        now,
      ).score.compareTo(matchFor(a, profile, now).score),
      OpportunitySort.soonest => 0,
      OpportunitySort.nearest => a.distanceKm.compareTo(b.distanceKm),
      OpportunitySort.mostNeeded => emptiness(b).compareTo(emptiness(a)),
    };
    return order != 0 ? order : first(a).compareTo(first(b));
  });
}
