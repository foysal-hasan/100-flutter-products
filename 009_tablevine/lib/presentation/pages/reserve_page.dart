import 'package:tablevine/core/core.dart';

import '../../domain/availability.dart';
import '../../domain/booking.dart';
import '../../domain/clock.dart';
import '../../domain/venue.dart';
import '../cubits/search_cubit.dart';
import '../formatting.dart';
import '../widgets/day_strip.dart';
import '../widgets/slot_chips.dart';
import 'alert_sheet.dart';
import 'confirm_page.dart';

/// Date, party and time for [venue]. Pass [existing] to move a booking.
class ReservePage extends StatefulWidget {
  const ReservePage({super.key, required this.venue, this.existing});

  final Venue venue;
  final Booking? existing;

  @override
  State<ReservePage> createState() => _ReservePageState();
}

class _ReservePageState extends State<ReservePage> {
  late DateTime _day;
  late int _party;

  @override
  void initState() {
    super.initState();
    final search = context.read<SearchCubit>().state;
    _day = widget.existing?.at.dateOnly ?? search.day;
    _party = (widget.existing?.party ?? search.party).clamp(
      1,
      widget.venue.maxParty,
    );
  }

  @override
  Widget build(BuildContext context) {
    final venue = widget.venue;
    final existing = widget.existing;
    final slots = availableSlots(
      venue: venue,
      day: _day,
      party: _party,
      now: Clock.now(),
      bookings: context.watch<CollectionCubit<Booking>>().items,
      editingId: existing?.id,
    );
    void open(TableSlot slot) => context.push<void>(
      ConfirmPage(venue: venue, slot: slot, party: _party, existing: existing),
    );
    final groups = [
      ('Lunch', slots.where((s) => s.time.hour < 16).toList()),
      ('Dinner', slots.where((s) => s.time.hour >= 16).toList()),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? venue.name : 'Move your table'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  countLabel(_party, 'guest'),
                  style: context.text.titleLarge,
                ),
              ),
              QuantityStepper(
                value: _party,
                max: venue.maxParty,
                onChanged: (v) => setState(() => _party = v),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          DayStrip(
            days: bookingDays(Clock.now()),
            selected: _day,
            isEnabled: venue.isOpenOn,
            onSelected: (v) => setState(() => _day = v),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'The table is yours for '
            '${sittingMinutes(_party) ~/ 60} h ${sittingMinutes(_party) % 60} '
            'min.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          for (final (title, times) in groups)
            if (times.isNotEmpty) ...[
              SectionHeader(title),
              SlotChips(slots: times, selected: existing?.at, onSelected: open),
            ],
          if (slots.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Gap.xl),
              child: venue.isOpenOn(_day)
                  ? EmptyState(
                      icon: Icons.table_restaurant_outlined,
                      title: 'Fully booked',
                      message:
                          'Try fewer guests or another day, or let us watch '
                          'this evening for you.',
                      actionLabel: 'Notify me',
                      onAction: () => showAlertSheet(
                        context,
                        venue: venue,
                        day: _day,
                        party: _party,
                      ),
                    )
                  : EmptyState(
                      icon: Icons.nightlight_outlined,
                      title: 'Closed that day',
                      message: '${closedLabel(venue.closedWeekdays)}.',
                    ),
            ),
        ],
      ),
    );
  }
}
