import 'package:nestling/core/core.dart';

import '../../domain/order.dart';
import '../home_desk.dart';
import '../widgets/room_scene.dart';
import 'order_detail_page.dart';

/// Confirmation after checkout.
class OrderPlacedPage extends StatelessWidget {
  const OrderPlacedPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final order = context.watch<CollectionCubit<Order>>().byId(orderId);
    if (order == null) return Scaffold(appBar: AppBar());
    final catalog = watchCatalog(context);
    final pieces = [for (final line in order.lines) ?catalog[line.furnitureId]];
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
                          height: 220,
                          child: RoomScene(
                            pieces.take(4).toList(),
                            radius: 28,
                            finishes: {
                              for (final line in order.lines)
                                line.furnitureId: line.finish,
                            },
                          ),
                        ),
                        const SizedBox(height: Gap.xl),
                        Text(
                          'We come ${Fmt.pattern('EEEE d MMMM', order.deliveryDay)}',
                          style: context.text.headlineSmall,
                        ),
                        const SizedBox(height: Gap.sm),
                        Text(
                          'Between ${order.window.label.replaceFirst('to', 'and')}. '
                          'Clear a path from the door and measure once more '
                          'if you moved anything.',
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
                child: const Text('View order'),
              ),
              TextButton(
                onPressed: context.pop<void>,
                child: const Text('Back home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
