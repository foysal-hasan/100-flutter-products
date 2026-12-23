import 'package:gadgetry/core/core.dart';

import '../../domain/claim.dart';
import '../../domain/device.dart';
import '../../domain/gadget.dart';
import '../service_desk.dart';
import '../widgets/device_art.dart';
import '../widgets/store_widgets.dart';
import 'claim_form_page.dart';
import 'claim_page.dart';
import 'device_form_page.dart';
import 'gadget_page.dart';
import 'order_detail_page.dart';
import 'trade_in_page.dart';

class DevicePage extends StatelessWidget {
  const DevicePage({super.key, required this.deviceId});

  final String deviceId;

  Future<void> _remove(BuildContext context, Device device) async {
    final devices = context.read<CollectionCubit<Device>>();
    final messenger = ScaffoldMessenger.of(context);
    context.pop<void>();
    if (!await devices.remove(device.id)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${device.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => devices.add(device),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final device = watchDevices(
      context,
    ).where((d) => d.id == deviceId).firstOrNull;
    if (device == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.devices_other_rounded,
          title: 'This device is no longer listed',
        ),
      );
    }
    final now = DateTime.now();
    final gadgets = context.watch<CollectionCubit<Gadget>>();
    final gadget = gadgets.byId(device.gadgetId ?? '');
    final claims =
        context
            .watch<CollectionCubit<Claim>>()
            .items
            .where((c) => c.deviceId == device.id)
            .toList()
          ..sort((a, b) => b.filedAt.compareTo(a.filedAt));
    final open = claims.where((c) => c.isOpenAt(now)).firstOrNull;
    final accessories = gadgets.items
        .where((g) => g.worksWith.contains(device.gadgetId))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(device.name),
        actions: [
          if (device.orderId == null)
            PopupMenuButton<VoidCallback>(
              tooltip: 'Manage device',
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: () =>
                      context.push<void>(DeviceFormPage(existing: device)),
                  child: const Text('Edit'),
                ),
                PopupMenuItem(
                  value: () => _remove(context, device),
                  child: const Text('Remove'),
                ),
              ],
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SizedBox(
            height: 190,
            child: DeviceStage(
              kind: device.kind,
              color: gadget == null
                  ? const Color(0xFF6B7690)
                  : Color(gadget.color),
            ),
          ),
          const SizedBox(height: Gap.lg),
          _CoverCard(device),
          const SectionHeader('Details'),
          InfoRow('Serial number', device.serial),
          InfoRow('Bought', Fmt.date(device.purchasedAt)),
          InfoRow('Price', Fmt.money(device.price)),
          if (device.orderId != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push<void>(
                  OrderDetailPage(orderId: device.orderId!),
                ),
                child: Text('Order ${device.orderId}'),
              ),
            ),
          if (claims.isNotEmpty) const SectionHeader('Repairs'),
          for (final claim in claims)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(claim.issue.label),
              subtitle: Text(
                '${claim.isWithdrawn ? 'Withdrawn' : claim.stageAt(now).label}'
                ', ${Fmt.date(claim.filedAt)}',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(ClaimPage(claimId: claim.id)),
            ),
          if (accessories.isNotEmpty) const SectionHeader('Fits this device'),
          for (final accessory in accessories)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AccessoryRow(accessory),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          spacing: Gap.md,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.push<void>(const TradeInPage()),
                child: const Text('Trade in'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () => context.push<void>(
                  open == null
                      ? ClaimFormPage(device: device)
                      : ClaimPage(claimId: open.id),
                ),
                child: Text(open == null ? 'Report a fault' : 'Track repair'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverCard extends StatelessWidget {
  const _CoverCard(this.device);

  final Device device;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCovered = device.isCoveredAt(now);
    final days = device.coveredUntil.difference(now).inDays;
    return AppCard(
      child: Row(
        spacing: Gap.lg,
        children: [
          ProgressRing(
            value: device.coverLeft(now),
            size: 76,
            thickness: 8,
            color: goodColor(context),
            child: Icon(
              isCovered ? Icons.verified_user_outlined : Icons.shield_outlined,
              color: isCovered
                  ? goodColor(context)
                  : context.colors.onSurfaceVariant,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCovered
                      ? days > 60
                            ? '${days ~/ 30} months of cover left'
                            : '$days days of cover left'
                      : 'Cover has ended',
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  !isCovered
                      ? 'Ended ${Fmt.date(device.coveredUntil)}. Repairs are '
                            'quoted before we start.'
                      : device.hasShield
                      ? 'Shield plan: defects are free, accidents cost '
                            '${Fmt.money(Coverage.accidentFee, decimals: 0)}.'
                      : 'Warranty: defects are free, accidents are quoted.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
