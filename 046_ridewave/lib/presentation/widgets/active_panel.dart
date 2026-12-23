import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/ride.dart';
import '../actions/ride_actions.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/trip_cubit.dart';
import '../pages/driver_page.dart';
import 'bits.dart';
import 'message_sheet.dart';
import 'share_sheet.dart';

/// Live status of a requested trip.
class ActivePanel extends StatelessWidget {
  const ActivePanel({super.key, required this.trip});

  final TripState trip;

  @override
  Widget build(BuildContext context) {
    final searching = trip.phase == TripPhase.searching;
    final riding = trip.phase == TripPhase.riding;
    final driver = trip.driver!;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(switch (trip.phase) {
          TripPhase.searching => 'Finding your driver',
          TripPhase.arriving => 'Arriving in ${trip.minutesAway} min',
          _ => '${trip.minutesLeft} min to ${trip.destination!.name}',
        }, style: context.text.headlineSmall),
        const SizedBox(height: 4),
        Text(
          switch (trip.phase) {
            TripPhase.searching => 'Favourites near you are asked first.',
            TripPhase.arriving =>
              'Meet at ${trip.pickup.address}. '
                  'Look for the ${driver.colour.toLowerCase()} '
                  '${driver.vehicle}.',
            _ =>
              'Arriving around ${Fmt.time(DateTime.now().add(Duration(minutes: trip.minutesLeft)))}',
          },
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.lg),
        LinearProgressIndicator(
          value: searching ? null : trip.progress,
          minHeight: 6,
          borderRadius: BorderRadius.circular(6),
          color: context.colors.tertiary,
          backgroundColor: context.colors.outlineVariant,
        ),
        const SizedBox(height: Gap.lg),
        if (!searching) ...[
          _DriverCard(driver: driver),
          const SizedBox(height: Gap.md),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: _Quick(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: 'Message',
                  onTap: () => context.sheet<void>((_) => const MessageSheet()),
                ),
              ),
              Expanded(
                child: _Quick(
                  icon: Icons.share_location_rounded,
                  label: 'Share trip',
                  onTap: () => context.sheet<void>((_) => const ShareSheet()),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
        ],
        RouteSummary(points: trip.route),
        const SizedBox(height: Gap.md),
        const Divider(),
        InfoRow(
          context.paymentFor(trip)?.label ?? 'Cash',
          cents(trip.quote(trip.type, DateTime.now()).total),
          strong: true,
        ),
        if (context.watch<SettingsCubit>().state.quiet && !searching)
          const InfoRow('Ride preference', 'Quiet ride requested'),
        if (!riding) ...[
          const SizedBox(height: Gap.md),
          OutlinedButton(
            onPressed: context.cancelTrip,
            child: Text(
              trip.cancellationFee == 0
                  ? 'Cancel ride'
                  : 'Cancel ride, ${cents(trip.cancellationFee)} fee',
            ),
          ),
        ],
      ],
    );
  }
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({required this.driver});

  final Driver driver;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    onTap: () => context.push<void>(DriverPage(driverId: driver.id)),
    child: RowTile(
      leading: Avatar(driver.name, size: 50),
      title: driver.name,
      subtitle: '${driver.rating} stars, ${Fmt.number(driver.trips)} trips',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: context.colors.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          driver.plate,
          style: context.text.titleSmall?.copyWith(
            color: context.colors.onPrimary,
          ),
        ),
      ),
    ),
  );
}

class _Quick extends StatelessWidget {
  const _Quick({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: Icon(icon, size: 20),
    label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}
