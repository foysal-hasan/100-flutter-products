import 'package:solemate/core/core.dart';

import '../../domain/size_alert.dart';
import '../../domain/sneaker.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/product_thumb.dart';
import 'catalog_page.dart';
import 'sneaker_page.dart';

/// Every size the shopper is waiting for. Swipe or tap to remove.
class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  Future<void> _remove(BuildContext context, SizeAlert alert) async {
    final alerts = context.read<CollectionCubit<SizeAlert>>();
    final messenger = ScaffoldMessenger.of(context);
    if (!await alerts.remove(alert.id)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Alert removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => alerts.add(alert),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final shoes = context.watch<CollectionCubit<Sneaker>>();
    return Scaffold(
      appBar: AppBar(title: const Text('Size alerts')),
      body: CollectionView<SizeAlert>(
        empty: EmptyState(
          icon: Icons.straighten_rounded,
          title: 'No sizes watched',
          message: 'Tap a crossed-out size on any pair to start an alert.',
          actionLabel: 'Browse sneakers',
          onAction: () => context.push<void>(const CatalogPage()),
        ),
        builder: (context, alerts) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          itemCount: alerts.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
          itemBuilder: (context, index) {
            final alert = alerts[index];
            final shoe = shoes.byId(alert.sneakerId);
            if (shoe == null) return const SizedBox.shrink();
            return _AlertTile(
              alert,
              shoe,
              onRemove: () => _remove(context, alert),
            );
          },
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile(this.alert, this.shoe, {required this.onRemove});

  final SizeAlert alert;
  final Sneaker shoe;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isReady = alert.isReady(shoe, now);
    final next = shoe.nextRestock(alert.size, now);
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(SneakerPage(shoeId: shoe.id)),
      child: Row(
        spacing: Gap.md,
        children: [
          ProductThumb(productId: shoe.id),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${shoe.name}, ${context.sizes.format(alert.size)}',
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  isReady
                      ? 'Back in stock, ${shoe.availableAt(alert.size, now)} left'
                      : next == null
                      ? 'No delivery planned yet'
                      : 'Due ${Fmt.weekday(next.at)}',
                  style: context.text.bodySmall?.copyWith(
                    color: isReady
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                    fontWeight: isReady ? FontWeight.w700 : null,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove alert',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
