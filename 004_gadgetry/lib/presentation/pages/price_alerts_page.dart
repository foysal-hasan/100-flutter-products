import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';
import '../widgets/device_art.dart';
import '../widgets/price_alert_sheet.dart';
import '../widgets/store_widgets.dart';
import 'gadget_page.dart';

class PriceAlertsPage extends StatelessWidget {
  const PriceAlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final gadgets = context.watch<CollectionCubit<Gadget>>();
    return Scaffold(
      appBar: AppBar(title: const Text('Price alerts')),
      body: CollectionView<PriceAlert>(
        empty: const EmptyState(
          icon: Icons.notification_add_outlined,
          title: 'No alerts',
          message: 'Open a device and set the price you would pay.',
        ),
        builder: (context, alerts) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            for (final alert in alerts)
              if (gadgets.byId(alert.id) case final gadget?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                    onTap: () =>
                        context.push<void>(GadgetPage(gadgetId: gadget.id)),
                    child: Row(
                      spacing: Gap.md,
                      children: [
                        ProductThumb(gadgetId: gadget.id, size: 68),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                gadget.name,
                                style: context.text.titleMedium,
                              ),
                              Text(
                                'Now ${Fmt.money(gadget.price, decimals: 0)}, '
                                'waiting for '
                                '${Fmt.money(alert.target, decimals: 0)}',
                                style: context.text.bodyMedium,
                              ),
                              Text(
                                alert.isReached(gadget)
                                    ? 'Target reached'
                                    : '${Fmt.money(gadget.price - alert.target, decimals: 0)} to go',
                                style: context.text.titleSmall?.copyWith(
                                  color: alert.isReached(gadget)
                                      ? goodColor(context)
                                      : context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Change alert for ${gadget.name}',
                          onPressed: () => context.sheet<void>(
                            (_) => PriceAlertSheet(gadget: gadget),
                          ),
                          icon: const Icon(Icons.tune_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
