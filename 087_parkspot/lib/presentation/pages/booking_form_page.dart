import 'package:parkspot/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/lot.dart';
import '../../domain/pricing.dart';
import '../../domain/vehicle.dart';
import '../cubits/parking_desk.dart';
import '../widgets/common.dart';
import '../widgets/level_plan.dart';
import 'booking_page.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key, required this.lot, this.bay});

  final ParkingLot lot;
  final int? bay;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  static const _hours = [1, 2, 3, 4, 6, 8, 12, 24, 48];

  late DateTime _start = _firstStart();
  int _length = 2;
  String? _vehicleId;
  late int? _bay = widget.bay;
  bool _isBusy = false;

  /// The next full hour at least an hour away, or nine in the morning when that
  /// would be at night or outside opening hours.
  DateTime _firstStart() {
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day, now.hour + 2);
    final isFine =
        next.hour >= 7 &&
        next.hour <= 20 &&
        widget.lot.isOpenAt(next) &&
        widget.lot.isOpenAt(next.add(const Duration(hours: 2)));
    return isFine
        ? next
        : DateTime(now.year, now.month, now.day + (now.hour < 8 ? 0 : 1), 9);
  }

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: now.dateOnly,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (day == null || !mounted) return;
    setState(
      () => _start = DateTime(
        day.year,
        day.month,
        day.day,
        _start.hour,
        _start.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (time == null || !mounted) return;
    setState(
      () => _start = DateTime(
        _start.year,
        _start.month,
        _start.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _pay(Booking booking) async {
    setState(() => _isBusy = true);
    final booked = await ParkingDesk.of(context).book(booking);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (!booked) return;
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => BookingPage(bookingId: booking.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lot = widget.lot;
    final vehicles = sortedVehicles(
      context.watch<CollectionCubit<Vehicle>>().items,
    );
    final bookings = context.watch<CollectionCubit<Booking>>().items;
    final vehicle =
        vehicles.where((v) => v.id == _vehicleId).firstOrNull ??
        vehicles.firstOrNull;
    final end = _start.add(Duration(hours: _length));
    final bay =
        _bay ??
        (vehicle == null
            ? null
            : lot.suggestBay(
                vehicle,
                alsoTaken: {
                  for (final b in bookings)
                    if (b.lotId == lot.id &&
                        b.isUpcomingAt(DateTime.now()) &&
                        b.overlaps(_start, end))
                      b.bay,
                },
              ));
    final price = parkingCents(
      Duration(hours: _length),
      hourlyCents: lot.hourlyCents,
      dailyCapCents: lot.dailyCapCents,
    );
    final problem = vehicle == null
        ? 'Add a vehicle in the Garage tab first.'
        : bay == null
        ? 'No bay suits this vehicle at that time.'
        : bookingError(
                lot: lot,
                vehicle: vehicle,
                bay: bay,
                start: _start,
                end: end,
                now: DateTime.now(),
                bookings: bookings,
              ) ??
              (ParkingDesk.of(context).canPay(price)
                  ? null
                  : 'Add a valid card or top up your wallet.');
    return Scaffold(
      appBar: AppBar(title: const Text('Book ahead')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(lot.name, style: context.text.headlineSmall),
          Text(
            lot.address,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: _WhenTile(
                  label: 'Arrive on',
                  value: Fmt.weekday(_start),
                  icon: Icons.calendar_today_rounded,
                  onTap: _pickDay,
                ),
              ),
              Expanded(
                child: _WhenTile(
                  label: 'At',
                  value: Fmt.time(_start),
                  icon: Icons.schedule_rounded,
                  onTap: _pickTime,
                ),
              ),
            ],
          ),
          const SectionHeader('How long'),
          ChoiceChips<int>(
            values: _hours,
            selected: _length,
            labelOf: (h) => spanLabel(Duration(hours: h)),
            onSelected: (h) => setState(() => _length = h),
          ),
          const SectionHeader('Vehicle'),
          VehicleChoice(
            vehicles: vehicles,
            selected: vehicle,
            onSelected: (v) => setState(() => _vehicleId = v.id),
          ),
          SectionHeader(
            bay == null ? 'Bay' : 'Bay ${ParkingLot.bayLabel(bay)}',
            actionLabel: _bay == null ? null : 'Choose for me',
            onAction: () => setState(() => _bay = null),
          ),
          LevelPlan(
            lot: lot,
            selected: bay,
            onSelected: (value) => setState(() => _bay = value),
          ),
          const SizedBox(height: 20),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Column(
              children: [
                FactRow('Leave by', '${Fmt.weekday(end)}, ${Fmt.time(end)}'),
                FactRow(
                  'Free to cancel until',
                  Fmt.time(_start.subtract(const Duration(hours: 1))),
                ),
                FactRow('Pay now', money(price), isStrong: true),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (problem != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  problem,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.colors.error),
                ),
              ),
            FilledButton(
              onPressed: problem != null || _isBusy
                  ? null
                  : () => _pay(
                      Booking(
                        id: newId(),
                        lotId: lot.id,
                        lotName: lot.name,
                        bay: bay!,
                        plate: vehicle!.plate,
                        start: _start,
                        end: end,
                        paidCents: price,
                      ),
                    ),
              child: Text('Pay ${money(price)} and book'),
            ),
          ],
        ),
      ),
    );
  }
}

class _WhenTile extends StatelessWidget {
  const _WhenTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: Icon(icon, size: 20),
      ),
      child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );
}
