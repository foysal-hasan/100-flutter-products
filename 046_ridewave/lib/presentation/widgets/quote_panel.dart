import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/ride.dart';
import '../../domain/wallet.dart';
import '../actions/ride_actions.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/trip_cubit.dart';
import '../pages/route_page.dart';
import 'bits.dart';
import 'payment_sheet.dart';
import 'promo_sheet.dart';
import 'top_up_sheet.dart';

/// Ride types with upfront prices, payment, promo and the request button.
class QuotePanel extends StatelessWidget {
  const QuotePanel({super.key, required this.trip});

  final TripState trip;

  Future<void> _pay(BuildContext context) async {
    final trips = context.read<TripCubit>();
    final id = await context.sheet<String>(
      (_) => PaymentSheet(selected: context.paymentFor(trip)?.id),
    );
    if (id != null) trips.choosePayment(id);
  }

  Future<void> _promo(BuildContext context) async {
    final trips = context.read<TripCubit>();
    final choice = await context.sheet<({Promo? promo})>(
      (_) => PromoSheet(selected: trip.promo),
    );
    if (choice != null) trips.applyPromo(choice.promo);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<CollectionCubit<PaymentMethod>>();
    final drivers = context.watch<CollectionCubit<Driver>>().items;
    final balance = walletBalance(
      context.watch<CollectionCubit<WalletEntry>>().items,
    );
    final settings = context.watch<SettingsCubit>().state;
    final now = DateTime.now();
    final fare = trip.quote(trip.type, now);
    final payment = context.paymentFor(trip);
    final driver = matchDriver(drivers, trip.type);
    final short = payment?.kind == PaymentKind.wavecash
        ? fare.total - balance
        : 0;
    final expired = payment?.isExpired(now) ?? true;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 4),
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => context.push<void>(const RoutePage()),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 4, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${settings.distance(trip.km)}, about '
                          '${trip.minutes} min',
                          style: context.text.titleLarge,
                        ),
                      ),
                      Text(
                        trip.stops.isEmpty
                            ? 'Edit route'
                            : '${trip.stops.length} stop'
                                  '${trip.stops.length > 1 ? 's' : ''}',
                        style: context.text.labelLarge,
                      ),
                      const Icon(Icons.chevron_right_rounded, size: 20),
                    ],
                  ),
                ),
              ),
              if (demandAt(now) > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Text(
                    'Fares are ${Fmt.percent(demandAt(now) - 1)} higher than '
                    'usual right now.',
                    style: context.text.bodySmall?.copyWith(
                      color: const Color(0xFFD97706),
                    ),
                  ),
                ),
              for (final type in RideType.values)
                _TypeRow(
                  type: type,
                  fare: trip.quote(type, now),
                  selected: type == trip.type,
                  available: matchDriver(drivers, type) != null,
                ),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _Option(
                      icon: paymentIcon(payment?.kind ?? PaymentKind.cash),
                      label: payment?.label ?? 'Add payment',
                      onTap: () => _pay(context),
                    ),
                  ),
                  _Option(
                    icon: Icons.sell_outlined,
                    label: trip.promo?.code ?? 'Promo',
                    onTap: () => _promo(context),
                  ),
                  _Option(
                    icon: trip.business
                        ? Icons.work_rounded
                        : Icons.person_outline_rounded,
                    label: trip.business ? 'Business' : 'Personal',
                    onTap: () =>
                        context.read<TripCubit>().setBusiness(!trip.business),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: short > 0
                    ? OutlinedButton(
                        onPressed: () => context.sheet<void>(
                          (_) => TopUpSheet(needed: short),
                        ),
                        child: Text('Top up ${cents(short)} to ride'),
                      )
                    : FilledButton(
                        onPressed: driver == null || expired
                            ? null
                            : () => context.read<TripCubit>().request(driver),
                        child: Text(
                          expired
                              ? 'Choose a valid payment method'
                              : driver == null
                              ? 'No ${trip.type.label} nearby'
                              : 'Request ${trip.type.label}, '
                                    '${cents(fare.total)}',
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TypeRow extends StatelessWidget {
  const _TypeRow({
    required this.type,
    required this.fare,
    required this.selected,
    required this.available,
  });

  final RideType type;
  final Fare fare;
  final bool selected;
  final bool available;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: selected ? context.colors.surfaceContainerLowest : null,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        width: 1.6,
        color: selected ? context.colors.primary : Colors.transparent,
      ),
    ),
    child: Opacity(
      opacity: available ? 1 : 0.45,
      child: RowTile(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        leading: IconBadge(rideIcon(type)),
        title: type.label,
        subtitle: available
            ? '${type.etaMinutes} min away, ${type.seats} '
                  'seat${type.seats > 1 ? 's' : ''}'
            : 'No drivers nearby',
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(cents(fare.total), style: context.text.titleMedium),
            if (fare.discount > 0)
              Text(
                cents(fare.total + fare.discount),
                style: context.text.bodySmall?.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
        onTap: () => context.read<TripCubit>().chooseType(type),
      ),
    ),
  );
}

class _Option extends StatelessWidget {
  const _Option({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(icon, size: 19),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelLarge,
            ),
          ),
        ],
      ),
    ),
  );
}
