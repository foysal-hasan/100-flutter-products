import 'package:stockroom/core/core.dart';

import '../../domain/movement.dart';
import '../../domain/product.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/stock_desk.dart';
import '../pages/product_page.dart';
import 'blocks.dart';

extension LocationNames on BuildContext {
  String locationName(String? id) =>
      watch<CollectionCubit<Location>>().byId(id ?? '')?.name ??
      'Removed location';
}

class MovementTile extends StatelessWidget {
  const MovementTile(this.movement, {super.key, this.showProduct = true});

  final Movement movement;
  final bool showProduct;

  static Color color(BuildContext context, Movement m) =>
      m.type == MovementType.transfer
      ? const Color(0xFF2563EB)
      : m.signedQuantity < 0
      ? context.colors.tertiary
      : context.colors.primary;

  @override
  Widget build(BuildContext context) {
    final tone = color(context, movement);
    final place = movement.type == MovementType.transfer
        ? '${context.locationName(movement.locationId)} to ${context.locationName(movement.toLocationId)}'
        : context.locationName(movement.locationId);
    final units = movement.type == MovementType.transfer
        ? '${movement.quantity}'
        : '${movement.signedQuantity < 0 ? '−' : '+'}${movement.signedQuantity.abs()}';
    return InfoTile(
      onTap: () => context.sheet<void>((_) => MovementSheet(movement)),
      leading: IconTile(movement.type.icon, color: tone),
      title: showProduct ? movement.productName : movement.reason,
      subtitle: showProduct
          ? '${movement.reason} · $place'
          : '${Fmt.dayMonth(movement.date)}, ${Fmt.time(movement.date)} · $place',
      trailing: Text(
        units,
        style: context.text.titleMedium?.copyWith(color: tone),
      ),
    );
  }
}

class MovementSheet extends StatelessWidget {
  const MovementSheet(this.movement, {super.key});

  final Movement movement;

  Future<void> _reverse(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final desk = StockDesk.of(context);
    context.pop<void>();
    final done = await desk.reverse(movement);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          done
              ? 'Movement reversed'
              : 'Not enough stock left to reverse this movement',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final movements = context.watch<CollectionCubit<Movement>>().items;
    final isReversed = movements.any((m) => m.reverses == movement.id);
    final canReverse =
        context.role.canManage && !isReversed && movement.reverses == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(movement.productName, style: context.text.titleLarge),
        const SizedBox(height: 14),
        RowGroup(
          children: [
            DetailRow('Type', movement.type.label),
            DetailRow('Units', '${movement.quantity.abs()}'),
            DetailRow('Reason', movement.reason),
            DetailRow('From', context.locationName(movement.locationId)),
            if (movement.toLocationId != null)
              DetailRow('To', context.locationName(movement.toLocationId)),
            DetailRow(
              'When',
              '${Fmt.date(movement.date)}, ${Fmt.time(movement.date)}',
            ),
            if (movement.actor.isNotEmpty) DetailRow('By', movement.actor),
            if (movement.reference.isNotEmpty)
              DetailRow('Reference', movement.reference),
          ],
        ),
        const SizedBox(height: 14),
        OutlinedButton(
          onPressed: () => context
            ..pop<void>()
            ..push<void>(ProductPage(productId: movement.productId)),
          child: const Text('Open item'),
        ),
        if (isReversed || movement.reverses != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Muted(
              isReversed
                  ? 'This movement was reversed.'
                  : 'This entry reverses an earlier movement.',
              center: true,
            ),
          ),
        if (canReverse) ...[
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => _reverse(context),
            child: const Text('Reverse this movement'),
          ),
        ],
      ],
    );
  }
}
