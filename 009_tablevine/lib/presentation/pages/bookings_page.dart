import 'package:tablevine/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/clock.dart';
import '../../domain/table_alert.dart';
import '../widgets/booking_ticket.dart';
import '../widgets/option_row.dart';
import '../formatting.dart';
import 'alerts_page.dart';
import 'booking_page.dart';

enum _Tab { upcoming, past, cancelled }

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  _Tab _tab = _Tab.upcoming;

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final alerts = context
        .watch<CollectionCubit<TableAlert>>()
        .items
        .where((a) => !a.isExpiredAt(now))
        .length;
    return Scaffold(
      appBar: AppBar(title: const Text('Your tables')),
      body: CollectionView<Booking>(
        builder: (context, bookings) {
          final visible =
              bookings
                  .where(
                    (b) => switch (_tab) {
                      _Tab.upcoming => b.isUpcoming(now),
                      _Tab.past => b.isPast(now),
                      _Tab.cancelled => b.isCancelled,
                    },
                  )
                  .toList()
                ..sort(
                  (a, b) => _tab == _Tab.upcoming
                      ? a.at.compareTo(b.at)
                      : b.at.compareTo(a.at),
                );
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              SegmentedButton<_Tab>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: _Tab.upcoming, label: Text('Upcoming')),
                  ButtonSegment(value: _Tab.past, label: Text('Past')),
                  ButtonSegment(
                    value: _Tab.cancelled,
                    label: Text('Cancelled'),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (v) => setState(() => _tab = v.first),
              ),
              const SizedBox(height: Gap.lg),
              if (visible.isEmpty)
                EmptyState(
                  icon: Icons.event_seat_outlined,
                  title: switch (_tab) {
                    _Tab.upcoming => 'Nothing planned',
                    _Tab.past => 'No visits yet',
                    _Tab.cancelled => 'Nothing cancelled',
                  },
                  message: _tab == _Tab.upcoming
                      ? 'Good evenings start with a table.'
                      : null,
                  actionLabel: _tab == _Tab.upcoming ? 'Find a table' : null,
                  onAction: () => AppShell.goTo(context, 0),
                ),
              for (final b in visible)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: BookingTicket(
                    booking: b,
                    onTap: () => context.push<void>(BookingPage(id: b.id)),
                  ),
                ),
              if (_tab == _Tab.upcoming) ...[
                const SizedBox(height: Gap.sm),
                OptionGroupCard(
                  children: [
                    OptionRow(
                      icon: Icons.notifications_active_outlined,
                      title: 'Table alerts',
                      subtitle: alerts == 0
                          ? 'Watch a fully booked evening'
                          : '${countLabel(alerts, 'evening')} watched',
                      onTap: () => context.push<void>(const AlertsPage()),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
