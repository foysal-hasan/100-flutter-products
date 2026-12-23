import 'package:hirely/core/core.dart';

class ChatMessage extends Equatable {
  const ChatMessage(this.text, this.at, {required this.mine});

  final String text;
  final DateTime at;
  final bool mine;

  @override
  List<Object?> get props => [text, at, mine];
}

/// Chat with a recruiter about one job.
class Conversation extends Entity {
  const Conversation({
    required this.id,
    required this.jobId,
    required this.person,
    required this.title,
    required this.messages,
    this.unread = 0,
  });

  @override
  final String id;
  final String jobId;
  final String person;
  final String title;

  /// Oldest first.
  final List<ChatMessage> messages;
  final int unread;

  ChatMessage? get last => messages.lastOrNull;

  Conversation add(ChatMessage message) => Conversation(
    id: id,
    jobId: jobId,
    person: person,
    title: title,
    messages: [...messages, message],
    unread: message.mine ? 0 : unread + 1,
  );

  Conversation read() => Conversation(
    id: id,
    jobId: jobId,
    person: person,
    title: title,
    messages: messages,
  );

  @override
  List<Object?> get props => [id, jobId, person, title, messages, unread];
}
