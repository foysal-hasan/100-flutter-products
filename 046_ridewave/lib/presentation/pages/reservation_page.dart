import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/reservation.dart';
import '../../domain/wallet.dart';
import '../actions/ride_actions.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';
import '../widgets/city_map.dart';
import 'reservation_form_page.dart';

class ReservationPage extends StatelessWidget {
  const ReservationPage({super.key, required this.id});

  final String id;

  Future<void> _rideNow(BuildContext context, Reservation item) async {
    final cubit = context.read<CollectionCubit<Reservation>>();
    final confirmed = await context.confirm(
      title: 'Leave now instead?',
      message:
          'The reservation is replaced by an immediate ride at the '
          'current price.',
      action: 'Continue',
    );
    if (!confirmed || !context.mounted) return;
    context.planTrip(
      pickup: item.pickup,
      destination: item.destination,
      type: item.type,
      paymentId: item.paymentId,
    );
    await cubit.remove(item.id);
  }

  @override
  Widget build(BuildContext context) {
    final item = context.watch<CollectionCubit<Reservation>>().byId(id);
    if (item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'This reservation is gone',
          message: 'It was cancelled or already completed.',
        ),
      );
    }
    final now = DateTime.now();
    final free = item.at.subtract(const Duration(hours: 1));
    final fee = item.cancellationFee(now);
    final payment = context.watch<CollectionCubit<PaymentMethod>>().byId(
      item.paymentId,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservation'),
        actions: [
          TextButton(
            onPressed: () =>
                context.push<void>(ReservationFormPage(existing: item)),
            child: const Text('Change'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 190,
              child: CityMap(route: [item.pickup, item.destination]),
            ),
          ),
          const SizedBox(height: Gap.xl),
          Text(Fmt.time(item.at), style: context.text.displaySmall),
          Text(
            Fmt.pattern('EEEE, d MMMM', item.at),
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.md),
          Align(
            alignment: Alignment.centerLeft,
            child: Pill(
              fee == 0
                  ? 'Free to cancel until ${Fmt.dayMonth(free)}, '
                        '${Fmt.time(free)}'
                  : 'Cancelling now costs ${cents(fee)}',
              icon: fee == 0
                  ? Icons.check_circle_rounded
                  : Icons.info_outline_rounded,
              color: fee == 0 ? const Color(0xFF16A34A) : context.colors.error,
            ),
          ),
          const SizedBox(height: Gap.lg),
          AppCard(child: RouteSummary(points: [item.pickup, item.destination])),
          const SizedBox(height: Gap.md),
          AppCard(
            child: Column(
              children: [
                InfoRow('Ride type', item.type.label),
                InfoRow(
                  'Distance',
                  context.watch<SettingsCubit>().state.distance(item.km),
                ),
                InfoRow('Payment', payment?.label ?? 'Cash'),
                if (item.fare.demand > 0)
                  InfoRow('Busy-time pricing', cents(item.fare.demand)),
                const Divider(height: 20),
                InfoRow('Total', cents(item.fare.total), strong: true),
              ],
            ),
          ),
          if (item.note.isNotEmpty) ...[
            const SizedBox(height: Gap.md),
            AppCard(
              child: Row(
                spacing: 12,
                children: [
                  const Icon(Icons.sticky_note_2_outlined),
                  Expanded(child: Text(item.note)),
                ],
              ),
            ),
          ],
          const SizedBox(height: Gap.xl),
          FilledButton(
            onPressed: () => _rideNow(context, item),
            child: const Text('Ride now instead'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              if (await context.cancelReservation(item)) navigator.pop();
            },
            child: const Text('Cancel reservation'),
          ),
        ],
      ),
    );
  }
}
