import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../../domain/visit.dart';
import '../widgets/audio_player.dart';
import '../widgets/bits.dart';
import '../widgets/event_row.dart';
import '../widgets/show_cover.dart';
import 'events_page.dart';
import 'guide_settings_page.dart';
import 'inbox_page.dart';
import 'keypad_page.dart';
import 'ticket_form_page.dart';
import 'ticket_page.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  final _covers = PageController(viewportFraction: 0.88);

  @override
  void dispose() {
    _covers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final unread = unreadCount(context);
    final events =
        context
            .watch<CollectionCubit<MuseumEvent>>()
            .items
            .where((e) => e.start.isAfter(now))
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Museo'),
        actions: [
          IconButton(
            tooltip: 'Inbox',
            onPressed: () => context.push<void>(const InboxPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const GuideSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: CollectionView<Exhibition>(
        builder: (context, all) {
          final shows =
              all.where((s) => s.status(now) != ShowStatus.closed).toList()
                ..sort((a, b) {
                  if (a.isOnView(now) != b.isOnView(now)) {
                    return a.isOnView(now) ? -1 : 1;
                  }
                  return a.closes.compareTo(b.closes);
                });
          return ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 10,
                      color: Hours.isOpen(now)
                          ? const Color(0xFF16A34A)
                          : context.colors.onSurfaceVariant,
                    ),
                    Text(Hours.label(now), style: context.text.titleSmall),
                  ],
                ),
              ),
              SizedBox(
                height: 340,
                child: PageView(
                  controller: _covers,
                  padEnds: false,
                  children: [
                    for (final show in shows)
                      Padding(
                        padding: const EdgeInsets.only(left: 20),
                        child: ShowCover(show),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _VisitCard(),
                    const SizedBox(height: Gap.md),
                    AppCard(
                      onTap: () => context.push<void>(const KeypadPage()),
                      child: const RowTile(
                        padding: EdgeInsets.zero,
                        leading: IconBadge(Icons.dialpad_rounded),
                        title: 'Enter a wall number',
                        subtitle: 'Hear the story of the work before you',
                        trailing: Icon(Icons.chevron_right_rounded),
                      ),
                    ),
                    SectionHeader(
                      'Talks and workshops',
                      actionLabel: 'See all',
                      onAction: () => context.push<void>(const EventsPage()),
                    ),
                    for (final e in events.take(3)) EventRow(event: e),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The next ticket, or an invitation to book one.
class _VisitCard extends StatelessWidget {
  const _VisitCard();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final next =
        (context
                .watch<CollectionCubit<Ticket>>()
                .items
                .where((t) => t.isUpcoming(now))
                .toList()
              ..sort((a, b) => a.at.compareTo(b.at)))
            .firstOrNull;
    const white = Colors.white;
    return Material(
      color: const Color(0xFF7C2D12),
      child: InkWell(
        onTap: () => context.push<void>(
          next == null ? const TicketFormPage() : TicketPage(ticketId: next.id),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      next == null ? 'Plan your visit' : 'Your next visit',
                      style: context.text.labelLarge?.copyWith(
                        color: const Color(0xFFE9CFA0),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      next == null
                          ? 'Book an entry time'
                          : '${Fmt.weekday(next.at)}, ${Fmt.time(next.at)}',
                      style: context.text.headlineSmall?.copyWith(color: white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      next == null
                          ? 'From ${cents(Party.adultCents)}, under 12 free'
                          : next.party.label,
                      style: context.text.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                next == null
                    ? Icons.arrow_forward_rounded
                    : Icons.confirmation_number_outlined,
                color: white,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
