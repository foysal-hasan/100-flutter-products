import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../widgets/art_frame.dart';
import 'order_page.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Print orders')),
    body: CollectionView<PrintOrder>(
      empty: const EmptyState(
        icon: Icons.local_shipping_outlined,
        title: 'No prints yet',
        message: 'Open a work you love and order it for your wall.',
      ),
      builder: (context, orders) {
        final gallery = context.watchGallery();
        final sorted = [...orders]
          ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            for (final order in sorted)
              if (gallery.artwork(order.artworkId) case final work?)
                ArtRow(
                  work: work,
                  subtitle:
                      '${order.isCancelled ? 'Cancelled' : order.stageAt(DateTime.now()).label}'
                      '\n${order.size.label}, ${Fmt.date(order.placedAt)}',
                  trailing: Text(
                    Fmt.money(order.totalCents / 100),
                    style: context.text.titleMedium,
                  ),
                  onTap: () => context.push<void>(OrderPage(id: order.id)),
                ),
          ],
        );
      },
    ),
  );
}
