import 'package:velour/core/core.dart';

import '../../domain/order.dart';
import '../widgets/product_thumb.dart';
import 'booking_page.dart';
import 'order_detail_page.dart';

/// Confirmation after checkout.
class OrderPlacedPage extends StatelessWidget {
  const OrderPlacedPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final order = context.watch<CollectionCubit<Order>>().byId(orderId);
    if (order == null) return Scaffold(appBar: AppBar());
    final isTrial = order.kind == OrderKind.trial;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Close',
            onPressed: context.pop<void>,
            icon: const Icon(Icons.close_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          spacing: 8,
                          children: [
                            for (final line in order.lines.take(3))
                              Expanded(
                                child: ProductThumb(
                                  garmentId: line.garmentId,
                                  colour: line.colour,
                                  width: null,
                                  height: 190,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: Gap.xl),
                        Text(
                          isTrial ? 'Your box is on its way' : 'Thank you',
                          style: context.text.headlineLarge,
                        ),
                        const SizedBox(height: Gap.sm),
                        Text(
                          isTrial
                              ? 'Expect it ${Fmt.weekday(order.deliveredAt)}. '
                                    'You have until '
                                    '${Fmt.weekday(order.decideBefore)} to '
                                    'decide what stays.'
                              : '${order.id} arrives '
                                    '${Fmt.weekday(order.deliveredAt)}, '
                                    'pressed and ready to wear.',
                          style: context.text.bodyLarge,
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
                child: const Text('Follow the order'),
              ),
              const SizedBox(height: Gap.sm),
              OutlinedButton(
                onPressed: () => context.push<void>(const BookingPage()),
                child: const Text('Book a fitting'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
