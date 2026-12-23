import 'package:gadgetry/core/core.dart';

import '../../domain/order.dart';
import '../widgets/device_art.dart';
import '../widgets/store_widgets.dart';
import 'order_detail_page.dart';

/// Confirmation after checkout.
class OrderPlacedPage extends StatelessWidget {
  const OrderPlacedPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final order = context.watch<CollectionCubit<Order>>().byId(orderId);
    if (order == null) return Scaffold(appBar: AppBar());
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: 190,
                          child: Row(
                            spacing: 10,
                            children: [
                              for (final line in order.lines.take(2))
                                Expanded(
                                  child: ProductThumb(
                                    gadgetId: line.gadgetId,
                                    size: 190,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Gap.xl),
                        Text(
                          'Order placed',
                          style: context.text.headlineMedium,
                        ),
                        const SizedBox(height: Gap.sm),
                        Text(
                          'Arrives ${Fmt.weekday(order.deliveredAt)}. Your '
                          'devices then show up under My devices with their '
                          'warranty running.',
                          style: context.text.bodyLarge,
                        ),
                        const SizedBox(height: Gap.lg),
                        InfoRow('Order', order.id),
                        InfoRow('Total', Fmt.money(order.total)),
                        if (order.months > 1)
                          InfoRow('Payments', '${order.months} months'),
                        if (order.credit > 0)
                          InfoRow(
                            'Trade-in',
                            'Put the old device in the same box',
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.of(context).pushReplacement<void, void>(
                      MaterialPageRoute(
                        builder: (_) => OrderDetailPage(orderId: order.id),
                      ),
                    ),
                child: const Text('Track order'),
              ),
              TextButton(
                onPressed: context.pop<void>,
                child: const Text('Back to store'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
