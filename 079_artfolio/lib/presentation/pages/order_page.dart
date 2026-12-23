import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../widgets/art_frame.dart';
import '../widgets/room_view.dart';

/// Production timeline of one print order.
class OrderPage extends StatelessWidget {
  const OrderPage({super.key, required this.id});

  final String id;

  Future<void> _cancel(BuildContext context, PrintOrder order) async {
    final orders = context.read<CollectionCubit<PrintOrder>>();
    final confirmed = await context.confirm(
      title: 'Cancel this order?',
      message: 'Nothing has been printed yet, so it is free to cancel.',
      action: 'Cancel order',
    );
    if (!confirmed) return;
    await orders.update(order.cancel(DateTime.now()));
  }

  @override
  Widget build(BuildContext context) {
    final gallery = context.watchGallery();
    final order = gallery.orders.where((o) => o.id == id).firstOrNull;
    if (order == null) return Scaffold(appBar: AppBar());
    final now = DateTime.now();
    final work = gallery.artwork(order.artworkId);
    return Scaffold(
      appBar: AppBar(title: Text(order.number)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          if (work != null)
            RoomView(recipe: work.recipe, frame: order.frame, size: order.size),
          const SizedBox(height: 20),
          Text(
            order.isCancelled
                ? 'Cancelled ${Fmt.date(order.cancelledAt!)}'
                : order.stageAt(now).label,
            style: context.text.headlineMedium,
          ),
          const SizedBox(height: 16),
          if (!order.isCancelled)
            for (final (i, step) in order.timeline.indexed)
              _Step(
                label: step.stage.label,
                at: step.at,
                isDone: !step.at.isAfter(now),
                isLast: i == order.timeline.length - 1,
              ),
          const SectionHeader('Order'),
          if (work != null)
            ArtRow(
              work: work,
              subtitle:
                  '${order.quantity} x ${order.size.label}, '
                  '${order.paper.label.toLowerCase()}, '
                  '${order.frame.label.toLowerCase()}',
              trailing: Text(
                Fmt.money(order.totalCents / 100),
                style: context.text.titleMedium,
              ),
            ),
          const SizedBox(height: 10),
          Text(
            '${order.recipient}\n${order.address}',
            style: context.text.bodyLarge?.copyWith(height: 1.5),
          ),
          if (order.canCancel(now)) ...[
            const SizedBox(height: 22),
            OutlinedButton(
              onPressed: () => _cancel(context, order),
              child: const Text('Cancel order'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.label,
    required this.at,
    required this.isDone,
    required this.isLast,
  });

  final String label;
  final DateTime at;
  final bool isDone;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final tone = isDone
        ? context.colors.tertiary
        : context.colors.outlineVariant;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(top: 4),
                  color: tone,
                ),
                if (!isLast) Expanded(child: Container(width: 2, color: tone)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: Text(
                label,
                style: context.text.titleMedium?.copyWith(
                  color: isDone ? null : context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          Text(
            isDone ? Fmt.dayMonth(at) : 'about ${Fmt.dayMonth(at)}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
