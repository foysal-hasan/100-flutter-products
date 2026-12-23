import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../pots.dart';
import '../widgets/pot_jar.dart';

/// Drag pots into the order they should be filled and shown.
class OrderPage extends StatelessWidget {
  const OrderPage({super.key});

  void _reorder(BuildContext context, List<GoalProgress> pots, int a, int b) {
    final goals = [for (final p in pots) p.goal];
    final slots = [for (final g in goals) g.priority];
    goals.insert(b, goals.removeAt(a));
    final cubit = context.store<Goal>();
    for (final (i, goal) in goals.indexed) {
      if (goal.priority != slots[i]) {
        cubit.update(goal.copyWith(priority: slots[i]));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pots = context.watchPots().where((p) => p.goal.isActive).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Order of pots')),
      body: ReorderableListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        buildDefaultDragHandles: false,
        header: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            'The first pot gets money first when you share out "in order".',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        onReorderItem: (a, b) => _reorder(context, pots, a, b),
        children: [
          for (final (i, p) in pots.indexed)
            Padding(
              key: ValueKey(p.goal.id),
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
                child: Row(
                  spacing: 14,
                  children: [
                    Text('${i + 1}', style: context.text.titleMedium),
                    PotJar(progress: p, height: 46),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.goal.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall,
                          ),
                          Text(
                            p.isComplete
                                ? 'Full'
                                : '${context.money(p.remaining, decimals: 0)} missing',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    ReorderableDragStartListener(
                      index: i,
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.drag_indicator_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
