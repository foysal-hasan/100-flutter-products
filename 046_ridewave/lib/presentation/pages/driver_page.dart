import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/ride.dart';
import '../actions/ride_actions.dart';
import '../widgets/bits.dart';
import '../widgets/trip_rows.dart';

class DriverPage extends StatelessWidget {
  const DriverPage({super.key, required this.driverId});

  final String driverId;

  Future<void> _block(BuildContext context, Driver driver) async {
    final drivers = context.read<CollectionCubit<Driver>>();
    final confirmed = await context.confirm(
      title: 'Block ${driver.firstName}?',
      message: 'You will never be matched again. You can undo this later.',
      action: 'Block',
    );
    if (!confirmed) return;
    await drivers.update(driver.mark(blocked: true));
    if (context.mounted) {
      context.undoToast(
        '${driver.firstName} is blocked',
        () => drivers.update(driver),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final drivers = context.watch<CollectionCubit<Driver>>();
    final driver = drivers.byId(driverId);
    if (driver == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Driver not found',
        ),
      );
    }
    final together =
        context
            .watch<CollectionCubit<Ride>>()
            .items
            .where((r) => r.driverId == driverId && r.isCompleted)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (!driver.blocked)
            IconButton(
              tooltip: driver.favourite
                  ? 'Remove from favourites'
                  : 'Add to favourites',
              onPressed: () =>
                  drivers.update(driver.mark(favourite: !driver.favourite)),
              icon: Icon(
                driver.favourite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: driver.favourite ? const Color(0xFFE5484D) : null,
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Center(child: Avatar(driver.name, size: 92)),
          const SizedBox(height: Gap.md),
          Text(
            driver.name,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Driving with us since ${driver.since}',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xl),
          Row(
            spacing: 10,
            children: [
              for (final (value, label) in [
                ('${driver.rating}', 'Rating'),
                (Fmt.number(driver.trips), 'Trips'),
                ('${together.length}', 'With you'),
              ])
                Expanded(
                  child: StatTile(value: value, label: label),
                ),
            ],
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(driver.about, style: context.text.bodyLarge),
                const Divider(height: 28),
                InfoRow('Vehicle', '${driver.colour} ${driver.vehicle}'),
                InfoRow('Plate', driver.plate),
                InfoRow('Ride type', driver.type.label),
                InfoRow('Speaks', driver.languages),
              ],
            ),
          ),
          SectionHeader(
            together.isEmpty
                ? 'No trips together yet'
                : 'Trips together, ${cents(together.fold(0, (s, r) => s + r.total))}',
          ),
          for (final ride in together.take(5)) RideRow(ride: ride),
          const SizedBox(height: Gap.lg),
          if (driver.blocked)
            OutlinedButton(
              onPressed: () => drivers.update(driver.mark()),
              child: Text('Unblock ${driver.firstName}'),
            )
          else
            TextButton(
              onPressed: () => _block(context, driver),
              child: Text(
                'Do not match me with ${driver.firstName}',
                style: TextStyle(color: context.colors.error),
              ),
            ),
        ],
      ),
    );
  }
}

/// Favourite, met and blocked drivers.
class DriversPage extends StatelessWidget {
  const DriversPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Drivers')),
    body: CollectionView<Driver>(
      builder: (context, drivers) {
        final met = {
          for (final r in context.watch<CollectionCubit<Ride>>().items)
            r.driverId,
        };
        final groups = {
          'Favourites': drivers.where((d) => d.favourite),
          'You have met': drivers.where(
            (d) => met.contains(d.id) && !d.favourite && !d.blocked,
          ),
          'Blocked': drivers.where((d) => d.blocked),
        };
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            Text(
              'Favourites are asked first when they are nearby. Blocked '
              'drivers are never matched with you.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            for (final MapEntry(:key, :value) in groups.entries)
              if (value.isNotEmpty) ...[
                SectionHeader(
                  key,
                  padding: const EdgeInsets.only(top: 22, bottom: 4),
                ),
                for (final d in value)
                  RowTile(
                    leading: Avatar(d.name),
                    title: d.name,
                    subtitle: '${d.type.label}, ${d.vehicle}',
                    trailing: Pill(
                      '${d.rating}',
                      icon: Icons.star_rounded,
                      color: const Color(0xFFB7791F),
                    ),
                    onTap: () => context.push<void>(DriverPage(driverId: d.id)),
                  ),
              ],
          ],
        );
      },
    ),
  );
}
