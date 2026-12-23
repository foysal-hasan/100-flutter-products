import 'package:ridewave/core/core.dart';

import 'ride.dart';

enum TicketTopic {
  lostItem('I left something behind'),
  fare('My fare looks wrong'),
  driver('Driver or vehicle feedback'),
  safety('Safety concern');

  const TicketTopic(this.label);

  final String label;
}

class TicketMessage extends Equatable {
  const TicketMessage({
    required this.text,
    required this.at,
    this.fromRider = true,
  });

  final String text;
  final DateTime at;
  final bool fromRider;

  @override
  List<Object?> get props => [text, at, fromRider];
}

class Ticket extends Entity {
  const Ticket({
    required this.id,
    required this.rideId,
    required this.topic,
    required this.messages,
    this.resolved = false,
  });

  @override
  final String id;
  final String rideId;
  final TicketTopic topic;
  final List<TicketMessage> messages;
  final bool resolved;

  DateTime get updated => messages.last.at;
  bool get hasReply => !messages.last.fromRider;

  Ticket reply(TicketMessage message) => Ticket(
    id: id,
    rideId: rideId,
    topic: topic,
    messages: [...messages, message],
  );

  Ticket close() => Ticket(
    id: id,
    rideId: rideId,
    topic: topic,
    messages: messages,
    resolved: true,
  );

  @override
  List<Object?> get props => [id, rideId, topic, messages, resolved];
}

/// Explains why a new report for [ride] is not possible, or returns null.
String? reportBlocker(Ride ride, Iterable<Ticket> tickets, DateTime now) {
  if (!ride.canReport(now)) return 'Trips can be reported for 30 days';
  if (tickets.any((t) => t.rideId == ride.id && !t.resolved)) {
    return 'This trip already has an open request';
  }
  return null;
}

/// Someone who may follow the rider's trips.
class TrustedContact extends Entity {
  const TrustedContact({
    required this.id,
    required this.name,
    required this.phone,
    this.autoShare = false,
  });

  @override
  final String id;
  final String name;
  final String phone;

  /// Included in every trip share by default.
  final bool autoShare;

  @override
  List<Object?> get props => [id, name, phone, autoShare];
}
