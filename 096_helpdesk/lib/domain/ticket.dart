import 'package:helpdesk/core/core.dart';

import 'people.dart';

enum Priority {
  urgent('Urgent', Color(0xFFDC2626)),
  high('High', Color(0xFFEA580C)),
  normal('Normal', Color(0xFF0284C7)),
  low('Low', Color(0xFF64748B));

  const Priority(this.label, this.color);

  final String label;
  final Color color;
}

enum TicketStatus {
  open('Open', Color(0xFF0284C7)),
  pending('Pending', Color(0xFFB45309)),
  solved('Solved', Color(0xFF15803D));

  const TicketStatus(this.label, this.color);

  final String label;
  final Color color;
}

enum Channel {
  email('Email', Icons.mail_outline_rounded),
  chat('Chat', Icons.chat_bubble_outline_rounded),
  phone('Phone', Icons.call_outlined),
  web('Web form', Icons.language_rounded);

  const Channel(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum MessageKind { customer, reply, note }

class Message extends Equatable {
  const Message({
    required this.authorId,
    required this.body,
    required this.sentAt,
    required this.kind,
  });

  /// Agent id, or the customer id when [kind] is [MessageKind.customer].
  final String authorId;
  final String body;
  final DateTime sentAt;
  final MessageKind kind;

  @override
  List<Object?> get props => [authorId, body, sentAt, kind];
}

/// One line of a ticket's audit trail.
class TicketEvent extends Equatable {
  const TicketEvent({
    required this.at,
    required this.actorId,
    required this.text,
  });

  final DateTime at;
  final String actorId;
  final String text;

  @override
  List<Object?> get props => [at, actorId, text];
}

/// Time spent waiting on the customer; [to] is null while still waiting.
class Pause extends Equatable {
  const Pause(this.from, [this.to]);

  final DateTime from;
  final DateTime? to;

  @override
  List<Object?> get props => [from, to];
}

class Ticket extends Entity {
  const Ticket({
    required this.id,
    required this.subject,
    required this.customerId,
    required this.priority,
    required this.createdAt,
    this.topic = Topic.technical,
    this.channel = Channel.email,
    this.status = TicketStatus.open,
    this.assigneeId = '',
    this.tags = const [],
    this.messages = const [],
    this.events = const [],
    this.pauses = const [],
    this.solvedAt,
    this.rating,
    this.mergedInto = '',
  });

  @override
  final String id;
  final String subject;
  final String customerId;
  final Priority priority;
  final Topic topic;
  final Channel channel;
  final TicketStatus status;

  /// Empty when nobody owns the ticket.
  final String assigneeId;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime? solvedAt;
  final List<Message> messages;
  final List<TicketEvent> events;
  final List<Pause> pauses;

  /// Customer satisfaction from 1 to 5.
  final int? rating;

  /// Number of the ticket that continues this conversation.
  final String mergedInto;

  bool get isSolved => status == TicketStatus.solved;
  bool get isMerged => mergedInto.isNotEmpty;
  bool get isUnassigned => assigneeId.isEmpty;

  /// The customer wrote last, so an agent owes a reply.
  bool get awaitsReply {
    final public = messages.where((m) => m.kind != MessageKind.note);
    return !isSolved &&
        public.isNotEmpty &&
        public.last.kind == MessageKind.customer;
  }

  DateTime? get firstReplyAt =>
      messages.where((m) => m.kind == MessageKind.reply).firstOrNull?.sentAt;

  DateTime get updatedAt => [
    createdAt,
    ?solvedAt,
    ...messages.map((m) => m.sentAt),
    ...events.map((e) => e.at),
  ].reduce((a, b) => a.isAfter(b) ? a : b);

  Ticket copyWith({
    String? subject,
    String? customerId,
    Priority? priority,
    Topic? topic,
    Channel? channel,
    TicketStatus? status,
    String? assigneeId,
    List<String>? tags,
    List<Message>? messages,
    List<TicketEvent>? events,
    List<Pause>? pauses,
    DateTime? Function()? solvedAt,
    int? Function()? rating,
    String? mergedInto,
  }) => Ticket(
    id: id,
    subject: subject ?? this.subject,
    customerId: customerId ?? this.customerId,
    priority: priority ?? this.priority,
    topic: topic ?? this.topic,
    channel: channel ?? this.channel,
    status: status ?? this.status,
    assigneeId: assigneeId ?? this.assigneeId,
    tags: tags ?? this.tags,
    createdAt: createdAt,
    solvedAt: solvedAt == null ? this.solvedAt : solvedAt(),
    messages: messages ?? this.messages,
    events: events ?? this.events,
    pauses: pauses ?? this.pauses,
    rating: rating == null ? this.rating : rating(),
    mergedInto: mergedInto ?? this.mergedInto,
  );

  @override
  List<Object?> get props => [
    id,
    subject,
    customerId,
    priority,
    topic,
    channel,
    status,
    assigneeId,
    tags,
    createdAt,
    solvedAt,
    messages,
    events,
    pauses,
    rating,
    mergedInto,
  ];
}

/// The next free ticket number.
String nextTicketNumber(List<Ticket> tickets) =>
    '${tickets.fold(1000, (max, t) {
          final n = int.tryParse(t.id) ?? 0;
          return n > max ? n : max;
        }) + 1}';
