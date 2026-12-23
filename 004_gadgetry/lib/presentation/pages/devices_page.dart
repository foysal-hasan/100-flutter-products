import 'package:gadgetry/core/core.dart';

import '../../domain/claim.dart';
import '../../domain/device.dart';
import '../../domain/gadget.dart';
import '../service_desk.dart';
import '../widgets/device_art.dart';
import '../widgets/store_widgets.dart';
import 'claim_page.dart';
import 'device_form_page.dart';
import 'device_page.dart';
import 'trade_in_page.dart';

/// Everything the customer owns, with its cover and repairs.
class DevicesPage extends StatelessWidget {
  const DevicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final devices = watchDevices(context);
    final repairs = context
        .watch<CollectionCubit<Claim>>()
        .items
        .where((c) => c.isOpenAt(now))
        .toList();
    final covered = devices.where((d) => d.isCoveredAt(now)).length;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Text('My devices'),
        actions: [
          IconButton(
            tooltip: 'Register a device',
            onPressed: () => context.push<void>(const DeviceFormPage()),
            icon: const Icon(Icons.add_rounded),
          ),
          const InboxButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: devices.isEmpty
          ? EmptyState(
              icon: Icons.devices_other_rounded,
              title: 'No devices yet',
              message:
                  'What you buy here appears on its own. Register others to '
                  'keep track of their cover.',
              actionLabel: 'Register a device',
              onAction: () => context.push<void>(const DeviceFormPage()),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Text(
                  '$covered of ${devices.length} under warranty',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (repairs.isNotEmpty) const SectionHeader('In repair'),
                for (final claim in repairs)
                  AppCard(
                    onTap: () =>
                        context.push<void>(ClaimPage(claimId: claim.id)),
                    child: Row(
                      spacing: Gap.md,
                      children: [
                        Icon(
                          Icons.build_outlined,
                          color: context.colors.primary,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                claim.deviceName,
                                style: context.text.titleSmall,
                              ),
                              Text(
                                '${claim.stageAt(now).label}, back around '
                                '${Fmt.weekday(claim.reachedAt(ClaimStage.ready))}',
                                style: context.text.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                const SectionHeader('Devices'),
                for (final device in devices)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _DeviceTile(device),
                  ),
                const SizedBox(height: Gap.sm),
                OutlinedButton(
                  onPressed: () => context.push<void>(const TradeInPage()),
                  child: const Text('Trade in an old device'),
                ),
              ],
            ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile(this.device);

  final Device device;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCovered = device.isCoveredAt(now);
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(DevicePage(deviceId: device.id)),
      child: Row(
        spacing: 14,
        children: [
          SizedBox.square(dimension: 68, child: DeviceTileArt(device)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(device.name, style: context.text.titleMedium),
                Text(
                  isCovered
                      ? '${device.hasShield ? 'Shield plan' : 'Warranty'} '
                            'until ${Fmt.date(device.coveredUntil)}'
                      : 'Out of warranty',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.sm),
                LinearProgressIndicator(
                  value: device.coverLeft(now),
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(2),
                  color: goodColor(context),
                  backgroundColor: context.colors.outlineVariant,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

/// Picture of an owned device; hand-registered ones use a neutral colour.
class DeviceTileArt extends StatelessWidget {
  const DeviceTileArt(this.device, {super.key, this.padding = 7});

  final Device device;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final gadget = context.watch<CollectionCubit<Gadget>>().byId(
      device.gadgetId ?? '',
    );
    return DeviceStage(
      kind: device.kind,
      color: gadget == null ? const Color(0xFF6B7690) : Color(gadget.color),
      padding: padding,
    );
  }
}
