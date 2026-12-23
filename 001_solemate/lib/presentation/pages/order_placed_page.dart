import 'package:solemate/core/core.dart';

import '../../domain/order.dart';
import '../widgets/product_thumb.dart';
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
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Wrap(
                          spacing: Gap.md,
                          runSpacing: Gap.md,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final line in order.lines.take(3))
                              ProductThumb(
                                productId: line.productId,
                                size: order.lines.length == 1 ? 180 : 96,
                              ),
                          ],
                        ),
                        const SizedBox(height: Gap.xxl),
                        Text(
                          'Order placed',
                          style: context.text.headlineMedium,
                        ),
                        const SizedBox(height: Gap.sm),
                        Text(
                          '${order.id} should reach ${order.recipient} on '
                          '${Fmt.weekday(order.reachedAt(OrderStage.delivered))}. '
                          'You can cancel for the next few hours, until it is '
                          'packed.',
                          textAlign: TextAlign.center,
                          style: context.text.bodyLarge?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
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
              const SizedBox(height: Gap.sm),
              TextButton(
                onPressed: context.pop<void>,
                child: const Text('Keep browsing'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
