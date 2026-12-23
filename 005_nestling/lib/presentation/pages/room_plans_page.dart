import 'package:nestling/core/core.dart';

import '../../domain/floor_plan.dart';
import '../home_desk.dart';
import '../widgets/floor_plan_view.dart';
import '../widgets/home_widgets.dart';
import 'room_editor_page.dart';
import 'room_form_page.dart';

class RoomPlansPage extends StatelessWidget {
  const RoomPlansPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 20,
      title: const Text('My rooms'),
      actions: [
        IconButton(
          tooltip: 'New room',
          onPressed: () => context.push<void>(const RoomFormPage()),
          icon: const Icon(Icons.add_rounded),
        ),
        const InboxButton(),
        const SizedBox(width: 8),
      ],
    ),
    body: CollectionView<RoomPlan>(
      empty: EmptyState(
        icon: Icons.space_dashboard_outlined,
        title: 'No rooms yet',
        message:
            'Measure two walls and move furniture around before you buy it.',
        actionLabel: 'Measure a room',
        onAction: () => context.push<void>(const RoomFormPage()),
      ),
      builder: (context, plans) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        itemCount: plans.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) => _PlanCard(plans[index]),
      ),
    ),
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard(this.plan);

  final RoomPlan plan;

  @override
  Widget build(BuildContext context) {
    final catalog = watchCatalog(context);
    final spent = plan.spent(catalog);
    final isOver = spent > plan.budget;
    final count = plan.placements.length;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(RoomEditorPage(planId: plan.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 190,
            child: FloorPlanView(plan: plan, catalog: catalog),
          ),
          const SizedBox(height: Gap.md),
          Row(
            children: [
              Expanded(child: Text(plan.name, style: context.text.titleMedium)),
              Text(
                '${Fmt.number(plan.areaM2, decimals: 1)} m²',
                style: context.text.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          LinearProgressIndicator(
            value: plan.budget == 0 ? 0 : (spent / plan.budget).clamp(0, 1),
            minHeight: 7,
            borderRadius: BorderRadius.circular(7),
            color: isOver ? context.colors.error : context.colors.tertiary,
            backgroundColor: context.colors.outlineVariant,
          ),
          const SizedBox(height: 6),
          Text(
            '$count ${count == 1 ? 'piece' : 'pieces'}, '
            '${Fmt.money(spent, decimals: 0)} of '
            '${Fmt.money(plan.budget, decimals: 0)}',
            style: context.text.bodyMedium?.copyWith(
              color: isOver
                  ? context.colors.error
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
