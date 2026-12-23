import 'people.dart';
import 'ticket.dart';

/// State changes of a ticket. Each records an audit event.
extension TicketActions on Ticket {
  Ticket logged(String actorId, String text, DateTime now) => copyWith(
    events: [
      ...events,
      TicketEvent(at: now, actorId: actorId, text: text),
    ],
  );

  /// Pending pauses the SLA clock; any other status resumes it. Reopening
  /// clears the solved time and the rating.
  Ticket changeStatus(TicketStatus next, String actorId, DateTime now) {
    if (next == status || isMerged) return this;
    final resumed = [
      for (final p in pauses) p.to == null ? Pause(p.from, now) : p,
    ];
    return copyWith(
      status: next,
      pauses: next == TicketStatus.pending ? [...resumed, Pause(now)] : resumed,
      solvedAt: () => next == TicketStatus.solved ? now : null,
      rating: () => next == TicketStatus.solved ? rating : null,
    ).logged(
      actorId,
      isSolved ? 'reopened as ${next.label}' : 'set status to ${next.label}',
      now,
    );
  }

  Ticket changePriority(Priority next, String actorId, DateTime now) =>
      next == priority
      ? this
      : copyWith(priority: next).logged(
          actorId,
          'changed priority from ${priority.label} to ${next.label}',
          now,
        );

  Ticket assignTo(
    String agentId,
    String agentName,
    String actorId,
    DateTime now,
  ) => agentId == assigneeId
      ? this
      : copyWith(assigneeId: agentId).logged(
          actorId,
          agentId.isEmpty
              ? 'removed the assignee'
              : agentId == actorId
              ? 'took the ticket'
              : 'assigned $agentName',
          now,
        );

  /// Adds [body]. A customer message reopens a pending or solved ticket. A
  /// public reply sets [statusAfter] when given.
  Ticket post(
    String body,
    MessageKind kind,
    String authorId,
    DateTime now, {
    TicketStatus? statusAfter,
  }) {
    final next = copyWith(
      messages: [
        ...messages,
        Message(authorId: authorId, body: body, sentAt: now, kind: kind),
      ],
    );
    return switch (kind) {
      MessageKind.customer => next.changeStatus(
        TicketStatus.open,
        authorId,
        now,
      ),
      MessageKind.reply when statusAfter != null => next.changeStatus(
        statusAfter,
        authorId,
        now,
      ),
      _ => next,
    };
  }

  Ticket rate(int stars, String actorId, DateTime now) => isSolved
      ? copyWith(
          rating: () => stars.clamp(1, 5),
        ).logged(actorId, 'recorded a $stars star rating', now)
      : this;
}

/// Why [source] cannot be merged into [target], or null when it can.
String? mergeProblem(Ticket source, Ticket target) {
  if (source.id == target.id) return 'Choose a different ticket';
  if (source.isMerged || target.isMerged) return 'Already merged';
  if (source.customerId != target.customerId) {
    return 'Both tickets must belong to the same customer';
  }
  return null;
}

/// Moves the conversation of [source] into [target] in time order and closes
/// [source]. Returns `(source, target)`.
(Ticket, Ticket) mergeTickets(
  Ticket source,
  Ticket target,
  String actorId,
  DateTime now,
) {
  assert(mergeProblem(source, target) == null, 'Validate before merging');
  final messages = [...target.messages, ...source.messages]
    ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  return (
    source
        .changeStatus(TicketStatus.solved, actorId, now)
        .copyWith(mergedInto: target.id)
        .logged(actorId, 'merged into #${target.id}', now),
    target
        .copyWith(
          messages: messages,
          tags: {...target.tags, ...source.tags}.toList(),
        )
        .logged(actorId, 'merged #${source.id} into this ticket', now),
  );
}

int activeLoad(List<Ticket> tickets, String agentId) =>
    tickets.where((t) => !t.isSolved && t.assigneeId == agentId).length;

/// The online agent with the lightest relative load, preferring the team that
/// owns [topic]. Null when everyone is offline or full.
Agent? suggestAgent(List<Ticket> tickets, List<Agent> agents, Topic topic) {
  final free = [
    for (final a in agents)
      if (a.online && activeLoad(tickets, a.id) < a.capacity) a,
  ];
  final team = free.where((a) => a.team == topic).toList();
  final pool = team.isEmpty ? free : team;
  if (pool.isEmpty) return null;
  double load(Agent a) => activeLoad(tickets, a.id) / a.capacity;
  return pool.reduce((a, b) => load(b) < load(a) ? b : a);
}

/// Whether [role] may set the assignee of [ticket] to [agentId]. Agents may
/// take free tickets and release their own.
bool canAssign(Role role, Ticket ticket, String agentId) =>
    role.can(Permission.assignOthers) ||
    (agentId == meId && ticket.isUnassigned) ||
    (agentId.isEmpty && ticket.assigneeId == meId);
