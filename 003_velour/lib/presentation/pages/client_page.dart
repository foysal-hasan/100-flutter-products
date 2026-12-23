import 'package:velour/core/core.dart';

import '../../domain/address.dart';
import '../../domain/appointment.dart';
import '../../domain/garment.dart';
import '../../domain/measurements.dart';
import '../../domain/order.dart';
import '../widgets/house_widgets.dart';
import 'addresses_page.dart';
import 'appointments_page.dart';
import 'house_settings_page.dart';
import 'measurements_page.dart';
import 'order_detail_page.dart';
import 'orders_page.dart';
import 'saved_page.dart';

/// The client's file: open trials, appointments, orders and measurements.
class ClientPage extends StatelessWidget {
  const ClientPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final user = context.select((AccountCubit c) => c.state.user);
    final orders = context.watch<CollectionCubit<Order>>().items;
    final deciding = orders
        .where(
          (o) =>
              o.kind == OrderKind.trial &&
              !o.isCancelled &&
              o.trialPhaseAt(now) == TrialPhase.deciding,
        )
        .firstOrNull;
    final next =
        (context
                .watch<CollectionCubit<Appointment>>()
                .items
                .where((a) => a.isUpcoming(now))
                .toList()
              ..sort((a, b) => a.startsAt.compareTo(b.startsAt)))
            .firstOrNull;
    final body = context
        .watch<CollectionCubit<Measurements>>()
        .items
        .firstOrNull;
    final rows = <(String, String, Widget)>[
      (
        'Styling appointments',
        next == null
            ? 'None planned'
            : '${Fmt.weekday(next.startsAt)}, ${Fmt.time(next.startsAt)}',
        const AppointmentsPage(),
      ),
      ('Orders and trials', '${orders.length} in total', const OrdersPage()),
      (
        'Saved pieces',
        '${context.watch<CollectionCubit<SavedItem>>().items.length}',
        const SavedPage(),
      ),
      (
        'Measurements',
        body == null
            ? 'Not taken yet'
            : 'Size ${body.sizeFor(GarmentCut.dress) ?? 'made to measure'}, '
                  'shoe ${body.shoe}',
        const MeasurementsPage(),
      ),
      (
        'Addresses',
        '${context.watch<CollectionCubit<Address>>().items.length}',
        const AddressesPage(),
      ),
      ('Settings', 'Units, shop and account', const HouseSettingsPage()),
    ];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text('Your file'),
        actions: const [InboxButton(), SizedBox(width: 8)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            user?.name ?? 'Guest',
            style: context.text.headlineLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: Gap.lg),
          if (deciding != null)
            OptionRow(
              title: 'Your trial box is waiting',
              detail:
                  '${deciding.lines.length} pieces, decide by '
                  '${Fmt.weekday(deciding.decideBefore)}',
              isSelected: true,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  context.push<void>(OrderDetailPage(orderId: deciding.id)),
            ),
          for (final (title, detail, page) in rows)
            InkWell(
              onTap: () => context.push<void>(page),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: context.colors.outlineVariant),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: context.text.titleMedium),
                            Text(
                              detail,
                              style: context.text.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
