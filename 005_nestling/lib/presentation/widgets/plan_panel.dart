import 'package:nestling/core/core.dart';

import '../../domain/floor_plan.dart';
import '../../domain/furniture.dart';
import '../cubits/preferences_cubit.dart';
import '../home_desk.dart';
import '../pages/furniture_page.dart';
import 'finish_picker.dart';
import 'piece_picker.dart';
import 'room_scene.dart';

/// Rounded area under the floor plan.
class _Panel extends StatelessWidget {
  const _Panel({required this.children, required this.footer});

  final List<Widget> children;
  final Widget footer;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceContainerLow,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      side: BorderSide(color: context.colors.outlineVariant),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            children: children,
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          child: footer,
        ),
      ],
    ),
  );
}

/// Budget, problems and pieces of the whole room.
class PlanPanel extends StatelessWidget {
  const PlanPanel({
    super.key,
    required this.plan,
    required this.issues,
    required this.onSelected,
    required this.onBuy,
  });

  final RoomPlan plan;
  final List<PlanIssue> issues;
  final ValueChanged<String> onSelected;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final catalog = watchCatalog(context);
    final spent = plan.spent(catalog);
    final left = plan.budget - spent;
    return _Panel(
      footer: Row(
        spacing: Gap.md,
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () =>
                  context.sheet<void>((_) => PiecePicker(planId: plan.id)),
              child: const Text('Add piece'),
            ),
          ),
          Expanded(
            child: FilledButton(
              onPressed: plan.placements.isEmpty ? null : onBuy,
              child: Text(
                spent == 0 ? 'Buy' : 'Buy, ${Fmt.money(spent, decimals: 0)}',
              ),
            ),
          ),
        ],
      ),
      children: [
        Text(
          left >= 0
              ? '${Fmt.money(left, decimals: 0)} left of '
                    '${Fmt.money(plan.budget, decimals: 0)}'
              : '${Fmt.money(-left, decimals: 0)} over budget',
          style: context.text.titleMedium?.copyWith(
            color: left < 0 ? context.colors.error : null,
          ),
        ),
        const SizedBox(height: Gap.md),
        if (issues.isEmpty)
          _Line(
            icon: Icons.check_circle_rounded,
            color: context.colors.tertiary,
            text: plan.placements.isEmpty
                ? 'An empty room. Add the largest piece first.'
                : 'Everything fits and there is room to walk',
          ),
        for (final issue in issues)
          InkWell(
            onTap: () => onSelected(issue.placementIds.last),
            child: _Line(
              icon: Icons.error_rounded,
              color: context.colors.error,
              text: issue.message,
            ),
          ),
        const SizedBox(height: Gap.sm),
        for (final placement in plan.placements)
          if (catalog[placement.furnitureId] case final piece?)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ProductThumb(
                furnitureId: piece.id,
                finish: placement.finish,
                size: 46,
              ),
              title: Text(piece.name, style: context.text.titleSmall),
              subtitle: Text(placement.finish),
              trailing: Text(Fmt.money(piece.price, decimals: 0)),
              onTap: () => onSelected(placement.id),
            ),
      ],
    );
  }
}

/// Controls for the selected piece.
class SelectionPanel extends StatelessWidget {
  const SelectionPanel({
    super.key,
    required this.piece,
    required this.placement,
    required this.issues,
    required this.onTurn,
    required this.onFinish,
    required this.onRemove,
    required this.onDone,
  });

  final Furniture piece;
  final Placement placement;
  final List<PlanIssue> issues;
  final VoidCallback onTurn;
  final ValueChanged<String> onFinish;
  final VoidCallback onRemove;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final units = context.watch<PreferencesCubit>().state;
    return _Panel(
      footer: Row(
        spacing: Gap.md,
        children: [
          IconButton.outlined(
            tooltip: 'Remove from room',
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onTurn,
              icon: const Icon(Icons.rotate_right_rounded),
              label: const Text('Turn'),
            ),
          ),
          Expanded(
            child: FilledButton(onPressed: onDone, child: const Text('Done')),
          ),
        ],
      ),
      children: [
        Row(
          spacing: Gap.md,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(piece.name, style: context.text.titleMedium),
                  Text(
                    '${units.size([piece.widthCm, piece.depthCm])}, '
                    '${Fmt.money(piece.price, decimals: 0)}',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => context.push<void>(
                FurniturePage(furnitureId: piece.id, finish: placement.finish),
              ),
              child: const Text('Details'),
            ),
          ],
        ),
        const SizedBox(height: Gap.md),
        for (final issue in issues)
          _Line(
            icon: Icons.error_rounded,
            color: context.colors.error,
            text: issue.message,
          ),
        if (issues.isEmpty)
          Text(
            'Drag it on the plan. It aligns with walls when you let go.',
            style: context.text.bodyMedium,
          ),
        const SizedBox(height: Gap.lg),
        FinishPicker(
          piece: piece,
          selected: placement.finish,
          onSelected: onFinish,
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Icon(icon, size: 20, color: color),
        Expanded(child: Text(text, style: context.text.bodyMedium)),
      ],
    ),
  );
}
