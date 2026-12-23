import 'package:propertypro/core/core.dart';

import 'property.dart';

enum ViewingStatus {
  requested('Requested', Color(0xFFB45309)),
  confirmed('Confirmed', Color(0xFF15803D)),
  declined('Declined', Color(0xFFDC2626)),
  cancelled('Cancelled', Color(0xFF64748B));

  const ViewingStatus(this.label, this.color);

  final String label;
  final Color color;
}

class Viewing extends Entity {
  const Viewing({
    required this.id,
    required this.propertyId,
    required this.agentId,
    required this.at,
    this.visitor = '',
    this.isMine = true,
    this.isVideo = false,
    this.status = ViewingStatus.requested,
    this.stars = 0,
    this.feedback = '',
    this.events = const [],
  });

  @override
  final String id;
  final String propertyId;
  final String agentId;
  final DateTime at;

  /// Name of another buyer; empty for the signed-in one.
  final String visitor;
  final bool isMine;
  final bool isVideo;
  final ViewingStatus status;

  /// Buyer's impression from 1 to 5, 0 before it is given.
  final int stars;
  final String feedback;
  final List<ListingEvent> events;

  bool get isLive =>
      status == ViewingStatus.requested || status == ViewingStatus.confirmed;

  bool isUpcoming(DateTime now) => isLive && at.isAfter(now);

  bool wantsFeedback(DateTime now) =>
      isMine &&
      status == ViewingStatus.confirmed &&
      stars == 0 &&
      now.isAfter(at.add(const Duration(minutes: 30)));

  Viewing copyWith({
    DateTime? at,
    ViewingStatus? status,
    int? stars,
    String? feedback,
    List<ListingEvent>? events,
  }) => Viewing(
    id: id,
    propertyId: propertyId,
    agentId: agentId,
    at: at ?? this.at,
    visitor: visitor,
    isMine: isMine,
    isVideo: isVideo,
    status: status ?? this.status,
    stars: stars ?? this.stars,
    feedback: feedback ?? this.feedback,
    events: events ?? this.events,
  );

  Viewing logged(DateTime now, String actor, String text) =>
      copyWith(events: [...events, ListingEvent(now, actor, text)]);

  @override
  List<Object?> get props => [
    id,
    propertyId,
    agentId,
    at,
    visitor,
    isMine,
    isVideo,
    status,
    stars,
    feedback,
    events,
  ];
}

/// Hourly times on [day] when the agent is free and the buyer can get there.
/// In-person viewings need an hour of travel around the buyer's others. Agents
/// do not work on Sundays.
List<DateTime> viewingTimes({
  required DateTime day,
  required String agentId,
  required List<Viewing> viewings,
  required DateTime now,
  String? ignoreId,
}) {
  if (day.weekday == DateTime.sunday) return const [];
  final live = viewings.where((v) => v.isLive && v.id != ignoreId);
  return [
    for (var hour = 9; hour <= 18; hour++)
      DateTime(day.year, day.month, day.day, hour),
  ].where((start) {
    if (start.difference(now) < const Duration(hours: 2)) return false;
    return !live.any((v) {
      final gap = v.at.difference(start).inMinutes.abs();
      return (v.agentId == agentId && gap < 60) || (v.isMine && gap < 120);
    });
  }).toList();
}
