import 'package:helpdesk/core/core.dart';

import 'ticket.dart';

/// Office hours used by policies that do not run around the clock.
abstract final class OfficeHours {
  static const opens = 9;
  static const closes = 18;

  static bool isWorkday(DateTime d) => d.weekday <= DateTime.friday;

  /// Working time between two instants; zero when [to] is not after [from].
  static Duration between(DateTime from, DateTime to) {
    var total = Duration.zero;
    for (
      var day = from.dateOnly;
      !day.isAfter(to);
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      if (!isWorkday(day)) continue;
      final open = DateTime(day.year, day.month, day.day, opens);
      final close = DateTime(day.year, day.month, day.day, closes);
      final start = from.isAfter(open) ? from : open;
      final end = to.isBefore(close) ? to : close;
      if (end.isAfter(start)) total += end.difference(start);
    }
    return total;
  }
}

/// Response and resolution targets of one priority.
class SlaPolicy extends Entity {
  const SlaPolicy({
    required this.priority,
    required this.responseHours,
    required this.resolutionHours,
    this.officeHoursOnly = false,
  });

  final Priority priority;
  final int responseHours;
  final int resolutionHours;
  final bool officeHoursOnly;

  @override
  String get id => priority.name;

  static const defaults = [
    SlaPolicy(priority: Priority.urgent, responseHours: 1, resolutionHours: 4),
    SlaPolicy(priority: Priority.high, responseHours: 2, resolutionHours: 12),
    SlaPolicy(
      priority: Priority.normal,
      responseHours: 4,
      resolutionHours: 18,
      officeHoursOnly: true,
    ),
    SlaPolicy(
      priority: Priority.low,
      responseHours: 9,
      resolutionHours: 45,
      officeHoursOnly: true,
    ),
  ];

  static SlaPolicy of(Priority priority, List<SlaPolicy> policies) =>
      policies.where((p) => p.priority == priority).firstOrNull ??
      defaults.firstWhere((p) => p.priority == priority);

  SlaPolicy copyWith({
    int? responseHours,
    int? resolutionHours,
    bool? officeHoursOnly,
  }) => SlaPolicy(
    priority: priority,
    responseHours: responseHours ?? this.responseHours,
    resolutionHours: resolutionHours ?? this.resolutionHours,
    officeHoursOnly: officeHoursOnly ?? this.officeHoursOnly,
  );

  Duration elapsed(DateTime from, DateTime to) => officeHoursOnly
      ? OfficeHours.between(from, to)
      : to.isAfter(from)
      ? to.difference(from)
      : Duration.zero;

  @override
  List<Object?> get props => [
    priority,
    responseHours,
    resolutionHours,
    officeHoursOnly,
  ];
}

enum SlaState { onTrack, atRisk, breached, paused, met, missed }

/// A ticket measured against its policy at one moment.
class SlaStatus {
  SlaStatus(this.ticket, this.policy, this.now);

  final Ticket ticket;
  final SlaPolicy policy;
  final DateTime now;

  /// Policy time used so far, without the time spent waiting on the customer.
  late final Duration used = () {
    final end = ticket.solvedAt ?? now;
    var total = policy.elapsed(ticket.createdAt, end);
    for (final p in ticket.pauses) {
      final to = p.to == null || p.to!.isAfter(end) ? end : p.to!;
      total -= policy.elapsed(p.from, to);
    }
    return total.isNegative ? Duration.zero : total;
  }();

  Duration get target => Duration(hours: policy.resolutionHours);

  /// Negative once the target is missed.
  Duration get left => target - used;

  double get usedShare => (used.inSeconds / target.inSeconds).clamp(0.0, 1.0);

  bool get responseMissed =>
      policy.elapsed(ticket.createdAt, ticket.firstReplyAt ?? now) >
      Duration(hours: policy.responseHours);

  SlaState get state {
    if (ticket.isSolved) {
      return left.isNegative ? SlaState.missed : SlaState.met;
    }
    if (left.isNegative) return SlaState.breached;
    if (ticket.status == TicketStatus.pending) return SlaState.paused;
    return usedShare >= 0.7 ? SlaState.atRisk : SlaState.onTrack;
  }
}
