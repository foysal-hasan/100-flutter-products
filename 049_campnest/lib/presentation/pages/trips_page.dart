import 'package:campnest/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/site.dart';
import '../../domain/stay.dart';
import '../widgets/bits.dart';
import '../widgets/camp_scene.dart';
import 'booking_page.dart';

class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  bool _past = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your trips')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Upcoming')),
                ButtonSegment(value: true, label: Text('Past')),
              ],
              selected: {_past},
              onSelectionChanged: (v) => setState(() => _past = v.first),
            ),
          ),
        ),
        Expanded(
          child: CollectionView<Booking>(
            builder: (context, all) {
              final now = DateTime.now();
              bool isPast(Booking b) => switch (b.phase(now)) {
                BookingPhase.past || BookingPhase.cancelled => true,
                _ => false,
              };
              final shown = all.where((b) => isPast(b) == _past).toList()
                ..sort(
                  (a, b) => _past
                      ? b.dates.start.compareTo(a.dates.start)
                      : a.dates.start.compareTo(b.dates.start),
                );
              if (shown.isEmpty) {
                return EmptyState(
                  icon: Icons.event_available_outlined,
                  title: _past ? 'No past stays' : 'Nothing booked',
                  message: _past
                      ? 'Finished stays show up here.'
                      : 'Find a plot for your next weekend.',
                  actionLabel: _past ? null : 'Explore campsites',
                  onAction: () => AppShell.goTo(context, 0),
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  if (_past) _Stats(stats: CampStats(all, now)),
                  for (final (i, b) in shown.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: !_past && i == 0
                          ? _NextTrip(booking: b, now: now)
                          : _TripRow(booking: b, now: now),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _Stats extends StatelessWidget {
  const _Stats({required this.stats});

  final CampStats stats;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      spacing: 10,
      children: [
        for (final (label, value) in [
          ('Nights out', '${stats.nights}'),
          ('Campsites', '${stats.sites}'),
          ('Spent', cents(stats.spentCents)),
        ])
          Expanded(
            child: StatTile(label: label, value: value),
          ),
      ],
    ),
  );
}

String stayDates(StayDates d) =>
    '${Fmt.weekday(d.start)} to ${Fmt.weekday(d.end)}';

class _NextTrip extends StatelessWidget {
  const _NextTrip({required this.booking, required this.now});

  final Booking booking;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final site = context.watch<CollectionCubit<Campsite>>().byId(
      booking.siteId,
    );
    final days = booking.daysUntil(now);
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(BookingPage(bookingId: booking.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 170,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CampScene(
                  region: site?.region ?? '',
                  seed: booking.siteId.hashCode % 97,
                ),
                Positioned(
                  left: 16,
                  top: 14,
                  child: Text(
                    days <= 0
                        ? 'You are here'
                        : days == 1
                        ? 'Tomorrow'
                        : 'In $days days',
                    style: context.text.headlineMedium?.copyWith(
                      color: Colors.white,
                      shadows: const [
                        Shadow(blurRadius: 10, color: Color(0x80000000)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(booking.siteName, style: context.text.titleLarge),
                const SizedBox(height: 2),
                Text(
                  stayDates(booking.dates),
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Pill(
                      '${booking.plot.type.label} ${booking.plot.number}',
                      icon: booking.plot.type.icon,
                    ),
                    Pill('${booking.guests} guests', icon: Icons.group_rounded),
                    if (booking.codeVisible(now))
                      Pill(
                        'Code ${booking.code}',
                        icon: Icons.key_rounded,
                        color: context.colors.tertiary,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TripRow extends StatelessWidget {
  const _TripRow({required this.booking, required this.now});

  final Booking booking;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final site = context.watch<CollectionCubit<Campsite>>().byId(
      booking.siteId,
    );
    final reviewed = context.watch<CollectionCubit<SiteReview>>().items.any(
      (r) => r.bookingId == booking.id,
    );
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      onTap: () => context.push<void>(BookingPage(bookingId: booking.id)),
      child: RowTile(
        leading: SizedBox(
          width: 72,
          height: 64,
          child: CampScene(
            region: site?.region ?? '',
            seed: booking.siteId.hashCode % 97,
            radius: 12,
          ),
        ),
        title: booking.siteName,
        subtitle:
            '${Fmt.dayMonth(booking.dates.start)}, '
            '${booking.dates.nights} night'
            '${booking.dates.nights == 1 ? '' : 's'}',
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(cents(booking.paidCents), style: context.text.titleMedium),
            Text(
              switch (booking.phase(now)) {
                BookingPhase.cancelled => 'Cancelled',
                BookingPhase.past => reviewed ? 'Reviewed' : 'Add review',
                _ => 'in ${booking.daysUntil(now)} days',
              },
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
