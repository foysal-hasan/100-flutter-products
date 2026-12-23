import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/ticket.dart';
import '../../domain/ticket_actions.dart';
import '../desk.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble(this.message, {super.key});

  final Message message;

  static const _noteColor = Color(0xFFF59E0B);

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final name = desk.personName(message.authorId);
    final isNote = message.kind == MessageKind.note;
    final fromCustomer = message.kind == MessageKind.customer;
    final color = isNote
        ? _noteColor.withValues(alpha: 0.13)
        : fromCustomer
        ? context.colors.surfaceContainerLow
        : context.colors.primary.withValues(alpha: 0.10);
    return Padding(
      padding: EdgeInsets.only(
        bottom: Gap.md,
        left: fromCustomer ? 0 : 28,
        right: fromCustomer ? 28 : 0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isNote
                ? _noteColor.withValues(alpha: 0.5)
                : fromCustomer
                ? context.colors.outlineVariant
                : Colors.transparent,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.sm,
            children: [
              Row(
                spacing: Gap.sm,
                children: [
                  Avatar(name, size: 24),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelLarge,
                    ),
                  ),
                  if (isNote) const Icon(Icons.lock_outline_rounded, size: 14),
                  Text(
                    isNote
                        ? 'Internal · ${Fmt.ago(message.sentAt)}'
                        : Fmt.ago(message.sentAt),
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              SelectableText(message.body, style: context.text.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

/// Records how satisfied the customer was once a ticket is solved.
class RatingCard extends StatelessWidget {
  const RatingCard(this.ticket, {super.key});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                ticket.rating == null ? 'No rating yet' : 'Customer rating',
                style: context.text.titleSmall,
              ),
              Text(
                ticket.rating == null
                    ? 'Tap to record the answer'
                    : 'Tap to correct it',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        RatingStars(
          (ticket.rating ?? 0).toDouble(),
          size: 28,
          onChanged: (stars) => context.saveTickets(
            [ticket.rate(stars, meId, DateTime.now())],
            'Rating saved',
            previous: [ticket],
          ),
        ),
      ],
    ),
  );
}
