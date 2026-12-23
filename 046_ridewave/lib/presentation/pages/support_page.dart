import 'package:ridewave/core/core.dart';

import '../../domain/ride.dart';
import '../../domain/support.dart';
import '../widgets/bits.dart';
import 'ticket_form_page.dart';
import 'ticket_page.dart';

IconData topicIcon(TicketTopic topic) => switch (topic) {
  TicketTopic.lostItem => Icons.backpack_outlined,
  TicketTopic.fare => Icons.receipt_long_outlined,
  TicketTopic.driver => Icons.directions_car_outlined,
  TicketTopic.safety => Icons.health_and_safety_outlined,
};

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Support')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_ticket',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: () => context.push<void>(const TicketFormPage()),
      icon: const Icon(Icons.add_comment_outlined),
      label: const Text('New request'),
    ),
    body: CollectionView<Ticket>(
      empty: const EmptyState(
        icon: Icons.support_agent_rounded,
        title: 'No requests',
        message: 'Lost something or question a fare? Start a request.',
      ),
      builder: (context, tickets) {
        final rides = context.watch<CollectionCubit<Ride>>();
        final sorted = [...tickets]
          ..sort((a, b) => b.updated.compareTo(a.updated));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          itemCount: sorted.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final t = sorted[i];
            final ride = rides.byId(t.rideId);
            return AppCard(
              onTap: () => context.push<void>(TicketPage(ticketId: t.id)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RowTile(
                    padding: EdgeInsets.zero,
                    leading: IconBadge(topicIcon(t.topic)),
                    title: t.topic.label,
                    subtitle: ride == null
                        ? 'Trip removed'
                        : '${ride.destination.name}, '
                              '${Fmt.dayMonth(ride.date)}',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t.messages.last.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Pill(
                        t.resolved
                            ? 'Resolved'
                            : t.hasReply
                            ? 'Reply needed'
                            : 'Waiting for support',
                        color: t.resolved
                            ? context.colors.onSurfaceVariant
                            : t.hasReply
                            ? const Color(0xFF16A34A)
                            : const Color(0xFFD97706),
                      ),
                      Text(Fmt.ago(t.updated), style: context.text.bodySmall),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
  );
}
