import '../domain/people.dart';
import '../domain/ticket.dart';
import '../domain/ticket_actions.dart';

const _names = {
  'a1': 'Alex Morgan',
  'a2': 'Mara Ellison',
  'a3': 'Theo Park',
  'a4': 'Ines Duarte',
  'a5': 'Kofi Boateng',
  'a6': 'Yuki Tan',
};

/// Builds a ticket by replaying its history. [script] lines are
/// `minutes>kind>text`, where kind is `c` customer, `r` reply, `n` note,
/// `p` pending or `s` solved.
Ticket buildTicket(
  int number,
  double hoursAgo,
  int customer,
  Priority priority,
  Topic topic,
  Channel channel,
  String assignee,
  String subject,
  List<String> script, {
  List<String> tags = const [],
  int? rating,
}) {
  final created = DateTime.now().subtract(
    Duration(minutes: (hoursAgo * 60).round()),
  );
  final customerId = 'c$customer';
  var ticket =
      Ticket(
        id: '$number',
        subject: subject,
        customerId: customerId,
        priority: priority,
        topic: topic,
        channel: channel,
        tags: tags,
        createdAt: created,
      ).logged(
        customerId,
        'opened the ticket by ${channel.label.toLowerCase()}',
        created,
      );
  if (assignee.isNotEmpty) {
    ticket = ticket.assignTo(
      assignee,
      _names[assignee]!,
      number.isEven ? assignee : 'a4',
      created.add(const Duration(minutes: 6)),
    );
  }
  for (final line in script) {
    final [minutes, kind, ...rest] = line.split('>');
    final at = created.add(Duration(minutes: int.parse(minutes)));
    final body = rest.join('>');
    ticket = switch (kind) {
      'c' => ticket.post(body, MessageKind.customer, customerId, at),
      'r' => ticket.post(body, MessageKind.reply, assignee, at),
      'n' => ticket.post(body, MessageKind.note, assignee, at),
      'p' => ticket.changeStatus(TicketStatus.pending, assignee, at),
      _ => ticket.changeStatus(TicketStatus.solved, assignee, at),
    };
  }
  return rating == null
      ? ticket
      : ticket.rate(rating, customerId, ticket.solvedAt!);
}
