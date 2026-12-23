import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';
import '../../domain/pricing.dart';
import '../../domain/vehicle.dart';
import '../../domain/wallet.dart';
import '../cubits/parking_desk.dart';
import '../widgets/common.dart';

/// Buys or renews a monthly pass for one vehicle.
class PassPage extends StatefulWidget {
  const PassPage({super.key, required this.lot});

  final ParkingLot lot;

  @override
  State<PassPage> createState() => _PassPageState();
}

class _PassPageState extends State<PassPage> {
  String? _vehicleId;
  bool _isBusy = false;

  Future<void> _buy(Vehicle vehicle) async {
    final price = money(widget.lot.monthlyPassCents);
    final confirmed = await context.confirm(
      title: 'Buy this pass?',
      message: '$price for ${vehicle.name}, one month at ${widget.lot.name}.',
      action: 'Pay $price',
    );
    if (!confirmed || !mounted) return;
    setState(() => _isBusy = true);
    final isDone = await ParkingDesk.of(context).buyPass(widget.lot, vehicle);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (!isDone) return;
    context
      ..pop<void>()
      ..toast('Pass ready for ${vehicle.plate}');
  }

  @override
  Widget build(BuildContext context) {
    final lot = widget.lot;
    final now = DateTime.now();
    final vehicles = sortedVehicles(
      context.watch<CollectionCubit<Vehicle>>().items,
    );
    final vehicle =
        vehicles.where((v) => v.id == _vehicleId).firstOrNull ??
        vehicles.firstOrNull;
    final current = context
        .watch<CollectionCubit<ParkingPass>>()
        .items
        .where(
          (p) =>
              p.lotId == lot.id &&
              p.plate == vehicle?.plate &&
              p.until.isAfter(now),
        )
        .fold<DateTime?>(
          null,
          (end, p) => end == null || p.until.isAfter(end) ? p.until : end,
        );
    final from = current ?? now;
    final canPay = ParkingDesk.of(context).canPay(lot.monthlyPassCents);
    return Scaffold(
      appBar: AppBar(title: const Text('Monthly pass')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: context.colors.tertiary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: DefaultTextStyle(
              style: context.text.bodyLarge!.copyWith(
                color: context.colors.onTertiary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lot.name,
                    style: context.text.headlineSmall?.copyWith(
                      color: context.colors.onTertiary,
                    ),
                  ),
                  Text(lot.address),
                  const SizedBox(height: 28),
                  Text(
                    money(lot.monthlyPassCents),
                    style: context.text.displaySmall?.copyWith(
                      color: context.colors.onTertiary,
                    ),
                  ),
                  Text('${Fmt.date(from)} to ${Fmt.date(addMonth(from))}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final (icon, text) in [
            (Icons.all_inclusive_rounded, 'Come and go as often as you like'),
            (
              Icons.savings_outlined,
              'Cheaper after ${(lot.monthlyPassCents / lot.dailyCapCents).ceil()} full days',
            ),
            (Icons.badge_outlined, 'Tied to one plate, not transferable'),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Icon(icon, size: 22, color: context.colors.primary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(text, style: context.text.bodyLarge)),
                ],
              ),
            ),
          const SectionHeader('Vehicle'),
          VehicleChoice(
            vehicles: vehicles,
            selected: vehicle,
            onSelected: (v) => setState(() => _vehicleId = v.id),
          ),
          if (current != null) ...[
            const SizedBox(height: 12),
            Text(
              '${vehicle!.name} already has a pass until ${Fmt.date(current)}. '
              'The new month starts after it.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
          if (!canPay) ...[
            const SizedBox(height: 12),
            Text(
              'Add a valid card or top up your wallet first.',
              style: TextStyle(color: context.colors.error),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(
          onPressed: vehicle == null || !canPay || _isBusy
              ? null
              : () => _buy(vehicle),
          child: Text(current == null ? 'Buy pass' : 'Renew for a month'),
        ),
      ),
    );
  }
}
