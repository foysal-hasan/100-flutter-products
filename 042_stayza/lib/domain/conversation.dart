import 'package:stayza/core/core.dart';

import 'listing.dart';

class Message extends Equatable {
  const Message({
    required this.id,
    required this.text,
    required this.at,
    this.fromHost = false,
    this.isAutomatic = false,
  });

  final String id;
  final String text;
  final DateTime at;
  final bool fromHost;

  /// Answered from the listing's details instead of by a person.
  final bool isAutomatic;

  @override
  List<Object?> get props => [id, text, at, fromHost, isAutomatic];
}

/// Chat with the host of one listing.
class Conversation extends Entity {
  const Conversation({
    required this.id,
    required this.listingId,
    this.messages = const [],
    this.unread = 0,
  });

  @override
  final String id;
  final String listingId;
  final List<Message> messages;
  final int unread;

  Message? get last => messages.lastOrNull;

  Conversation adding(List<Message> more) => Conversation(
    id: id,
    listingId: listingId,
    messages: [...messages, ...more],
    unread: unread,
  );

  Conversation get asRead =>
      Conversation(id: id, listingId: listingId, messages: messages);

  @override
  List<Object?> get props => [id, listingId, messages, unread];
}

/// Answers common questions from the details of [listing]; null when a person
/// needs to reply.
String? instantAnswer(Listing listing, String question) {
  final q = question.toLowerCase();
  bool asks(List<String> words) => words.any(q.contains);
  String hour(int h) => '${h.toString().padLeft(2, '0')}:00';
  if (asks(['check-in', 'check in', 'arrive', 'arrival'])) {
    return 'Check-in starts at ${hour(listing.checkInHour)}. Door details '
        'appear in your trip two days before you arrive.';
  }
  if (asks(['check-out', 'check out', 'checkout', 'leave'])) {
    return 'Check-out is by ${hour(listing.checkOutHour)}.';
  }
  if (asks(['pet', 'dog', 'cat '])) {
    return listing.petsAllowed
        ? 'Yes, pets are welcome here.'
        : 'Sorry, pets cannot stay at this home.';
  }
  if (asks(['cancel', 'refund'])) return listing.policy.summary;
  for (final amenity in ['Wifi', 'Kitchen', 'Workspace', 'Pool', 'Parking']) {
    if (q.contains(amenity.toLowerCase())) {
      return listing.amenities.contains(amenity)
          ? 'Yes, ${amenity.toLowerCase()} is included.'
          : 'This home does not have ${amenity.toLowerCase()}.';
    }
  }
  return null;
}
