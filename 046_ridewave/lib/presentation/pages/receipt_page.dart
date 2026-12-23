import 'package:flutter/services.dart';
import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/ride.dart';
import '../../domain/support.dart';
import '../../domain/wallet.dart';
import '../actions/ride_actions.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';
import '../widgets/city_map.dart';
import 'driver_page.dart';
import 'ticket_form_page.dart';

class ReceiptPage extends StatelessWidget {
  const ReceiptPage({super.key, required this.rideId});

  final String rideId;

  Future<void> _copy(BuildContext context, Ride ride) async {
    await Clipboard.setData(
      ClipboardData(
        text:
            'RideWave receipt\n${Fmt.date(ride.date)} ${Fmt.time(ride.date)}\n'
            '${ride.pickup.name} to ${ride.destination.name}\n'
            '${ride.type.label}, ${ride.km.toStringAsFixed(1)} km\n'
            'Fare ${cents(ride.fare.total)}, tip ${cents(ride.tip)}\n'
            'Total ${cents(ride.total)}',
      ),
    );
    if (context.mounted) context.toast('Receipt copied');
  }

  @override
  Widget build(BuildContext context) {
    final ride = context
        .watch<CollectionCubit<Ride>>()
        .items
        .where((r) => r.id == rideId)
        .firstOrNull;
    if (ride == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.receipt_long,
          title: 'Trip not found',
        ),
      );
    }
    final driver = context.watch<CollectionCubit<Driver>>().byId(ride.driverId);
    final tickets = context.watch<CollectionCubit<Ticket>>().items;
    final blocker = reportBlocker(ride, tickets, DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: Text(ride.isCompleted ? 'Receipt' : 'Cancelled ride'),
        actions: [
          IconButton(
            tooltip: 'Copy receipt',
            onPressed: () => _copy(context, ride),
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 170,
              child: CityMap(
                route: [ride.pickup, ...ride.stops, ride.destination],
              ),
            ),
          ),
          const SizedBox(height: Gap.xl),
          Text(cents(ride.total), style: context.text.displaySmall),
          const SizedBox(height: 4),
          Text(
            '${Fmt.pattern('EEEE, d MMMM', ride.date)} at '
            '${Fmt.time(ride.date)}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          AppCard(
            child: Column(
              children: [
                RouteSummary(
                  points: [ride.pickup, ...ride.stops, ride.destination],
                ),
                if (ride.isCompleted) ...[
                  const Divider(height: 28),
                  _TripFacts(ride: ride),
                ],
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          _FareCard(ride: ride),
          const SizedBox(height: Gap.md),
          if (driver != null) ...[
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              onTap: () => context.push<void>(DriverPage(driverId: driver.id)),
              child: RowTile(
                leading: Avatar(driver.name, size: 46),
                title: driver.name,
                subtitle: '${driver.vehicle}, ${driver.plate}',
                trailing: ride.rating > 0
                    ? Pill(
                        '${ride.rating}.0',
                        icon: Icons.star_rounded,
                        color: const Color(0xFFB7791F),
                      )
                    : const Icon(Icons.chevron_right_rounded),
              ),
            ),
            const SizedBox(height: Gap.md),
          ],
          Card(
            child: SwitchListTile(
              title: const Text('Business trip'),
              subtitle: const Text('Included in your expense report'),
              value: ride.business,
              onChanged: (v) => context.read<CollectionCubit<Ride>>().update(
                ride.copyWith(business: v),
              ),
            ),
          ),
          const SizedBox(height: Gap.xl),
          if (ride.canRate(DateTime.now()))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FilledButton(
                onPressed: () => context.rate(ride),
                child: Text(
                  ride.rating == 0 ? 'Rate this trip' : 'Change rating or tip',
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => context.planTrip(
              pickup: ride.pickup,
              destination: ride.destination,
              stops: ride.stops,
              type: ride.type,
            ),
            icon: const Icon(Icons.replay_rounded, size: 20),
            label: const Text('Book this route again'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: blocker != null
                ? null
                : () => context.push<void>(TicketFormPage(rideId: ride.id)),
            child: Text(blocker ?? 'Get help with this trip'),
          ),
        ],
      ),
    );
  }
}

class _TripFacts extends StatelessWidget {
  const _TripFacts({required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (value, label) in [
        (context.watch<SettingsCubit>().state.distance(ride.km), 'Distance'),
        ('${ride.minutes} min', 'Duration'),
        (ride.type.label, 'Ride type'),
      ])
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: context.text.titleSmall),
              Text(
                label,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class _FareCard extends StatelessWidget {
  const _FareCard({required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) {
    final fare = ride.fare;
    final payment = context.watch<CollectionCubit<PaymentMethod>>().byId(
      ride.paymentId,
    );
    return AppCard(
      child: Column(
        children: [
          for (final (label, amount) in [
            ('Base fare', fare.base),
            ('Distance', fare.distance),
            ('Stops', fare.stops),
            ('Busy-time pricing', fare.demand),
            ('Cancellation fee', fare.cancellation),
            ('Tip', ride.tip),
          ])
            if (amount > 0) InfoRow(label, cents(amount)),
          if (fare.discount > 0)
            InfoRow(
              'Promo ${ride.promoCode ?? ''}',
              '-${cents(fare.discount)}',
              color: const Color(0xFF16A34A),
            ),
          const Divider(height: 20),
          InfoRow(
            payment?.label ?? 'Removed card',
            cents(ride.total),
            strong: true,
          ),
        ],
      ),
    );
  }
}
