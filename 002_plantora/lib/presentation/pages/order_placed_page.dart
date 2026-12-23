import 'package:plantora/core/core.dart';

import '../../domain/order.dart';
import '../../domain/plant.dart';
import '../widgets/plant_art.dart';
import 'order_detail_page.dart';

/// Confirmation after checkout.
class OrderPlacedPage extends StatelessWidget {
  const OrderPlacedPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final order = context.watch<CollectionCubit<Order>>().byId(orderId);
    if (order == null) return Scaffold(appBar: AppBar());
    final species = context.watch<CollectionCubit<Plant>>();
    final plants = [
      for (final line in order.lines)
        if (line.isPlant) ?species.byId(line.productId),
    ];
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
                        if (plants.isNotEmpty)
                          SizedBox(
                            height: 200,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (final plant in plants.take(2))
                                  Flexible(child: PlantArt(plant)),
                              ],
                            ),
                          ),
                        const SizedBox(height: Gap.xl),
                        Text(
                          'See you ${Fmt.pattern('EEEE', order.deliveryDay)}',
                          style: context.text.headlineMedium,
                        ),
                        const SizedBox(height: Gap.sm),
                        Text(
                          '${order.id} leaves the greenhouse the evening '
                          'before. Once it arrives, add your plants to the '
                          'garden from the order and we plan their care.',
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
                child: const Text('View order'),
              ),
              const SizedBox(height: Gap.sm),
              TextButton(
                onPressed: context.pop<void>,
                child: const Text('Back to Plantora'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
