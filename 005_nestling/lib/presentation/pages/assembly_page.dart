import 'package:nestling/core/core.dart';

import '../../domain/assembly.dart';
import '../../domain/furniture.dart';
import '../../domain/order.dart';
import '../widgets/home_widgets.dart';
import '../widgets/part_sheet.dart';
import '../widgets/room_scene.dart';

/// Step-by-step guide that remembers progress and orders missing parts.
class AssemblyPage extends StatelessWidget {
  const AssemblyPage({super.key, required this.itemId});

  final String itemId;

  Future<void> _toggle(BuildContext context, int step) async {
    final all = context.read<CollectionCubit<AssemblyProgress>>();
    final current = all.byId(itemId);
    if (current == null) {
      await all.add(AssemblyProgress(id: itemId, doneSteps: {step}));
    } else {
      await all.update(current.toggle(step));
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final item = ownedItems(
      context.watch<CollectionCubit<Order>>().items,
      now,
    ).where((i) => i.id == itemId).firstOrNull;
    final piece = context.watch<CollectionCubit<Furniture>>().byId(
      item?.furnitureId ?? '',
    );
    if (item == null || piece == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.handyman_outlined,
          title: 'This piece is no longer at home',
        ),
      );
    }
    final done =
        context
            .watch<CollectionCubit<AssemblyProgress>>()
            .byId(itemId)
            ?.doneSteps ??
        const <int>{};
    final requests = context
        .watch<CollectionCubit<PartRequest>>()
        .items
        .where((r) => r.itemId == itemId)
        .toList();
    final isFinished = done.length >= piece.steps.length;
    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          SizedBox(
            height: 170,
            child: RoomScene([piece], finishes: {piece.id: item.finish}),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            isFinished
                ? 'All done, sit back'
                : '${done.length} of ${piece.steps.length} steps done',
            style: context.text.titleLarge,
          ),
          const SizedBox(height: Gap.sm),
          LinearProgressIndicator(
            value: piece.steps.isEmpty ? 1 : done.length / piece.steps.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: context.colors.tertiary,
            backgroundColor: context.colors.outlineVariant,
          ),
          const SizedBox(height: Gap.lg),
          for (final (i, step) in piece.steps.indexed)
            _StepTile(
              number: i + 1,
              step: step,
              isDone: done.contains(i),
              onTap: () => _toggle(context, i),
            ),
          SectionHeader(
            'Parts',
            actionLabel: 'Something missing?',
            onAction: () => context.sheet<void>(
              (_) => PartSheet(itemId: itemId, parts: piece.parts),
            ),
          ),
          for (final part in piece.parts)
            InfoRow('${part.code}  ${part.name}', '${part.count}'),
          if (requests.isNotEmpty) const SectionHeader('On its way'),
          for (final request in requests)
            InfoRow(
              '${request.quantity} x ${request.name}',
              request.hasArrived(now)
                  ? 'Arrived ${Fmt.dayMonth(request.arrivesAt)}'
                  : 'Arrives ${Fmt.weekday(request.arrivesAt)}',
            ),
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.number,
    required this.step,
    required this.isDone,
    required this.onTap,
  });

  final int number;
  final AssemblyStep step;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: isDone
                ? context.colors.tertiary
                : context.colors.outlineVariant,
            foregroundColor: isDone
                ? context.colors.onTertiary
                : context.colors.onSurface,
            child: isDone
                ? const Icon(Icons.check_rounded, size: 18)
                : Text('$number', style: context.text.labelLarge),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: context.text.titleSmall?.copyWith(
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (!isDone) Text(step.detail, style: context.text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
