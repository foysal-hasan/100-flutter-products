import 'package:nestling/core/core.dart';

import '../../domain/floor_plan.dart';
import '../../domain/furniture.dart';
import '../cubits/preferences_cubit.dart';
import '../home_desk.dart';
import '../widgets/floor_plan_view.dart';
import '../widgets/plan_panel.dart';
import 'cart_page.dart';
import 'room_form_page.dart';

/// Drag, turn and swap furniture on a true-to-scale floor plan.
class RoomEditorPage extends StatefulWidget {
  const RoomEditorPage({super.key, required this.planId, this.selectedId});

  final String planId;
  final String? selectedId;

  @override
  State<RoomEditorPage> createState() => _RoomEditorPageState();
}

class _RoomEditorPageState extends State<RoomEditorPage> {
  late String? _selectedId = widget.selectedId;

  CollectionCubit<RoomPlan> get _plans =>
      context.read<CollectionCubit<RoomPlan>>();

  Future<void> _delete(RoomPlan plan) async {
    final plans = _plans;
    final messenger = ScaffoldMessenger.of(context);
    context.pop<void>();
    if (!await plans.remove(plan.id)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${plan.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => plans.add(plan),
          ),
        ),
      );
  }

  Future<void> _buy(RoomPlan plan) async {
    final added = await HomeDesk.of(context).buyPlan(plan);
    if (!mounted) return;
    if (added > 0) await context.push<void>(const CartPage());
  }

  void _turn(RoomPlan plan, Placement placement, Furniture piece) {
    final turned = placement.copyWith(quarterTurns: placement.quarterTurns + 1);
    _plans.update(plan.withPlacement(plan.settle(turned, piece, snaps: false)));
  }

  Future<void> _remove(RoomPlan plan, Placement placement, String name) async {
    setState(() => _selectedId = null);
    if (!await _plans.update(plan.without(placement.id)) || !mounted) return;
    final plans = _plans;
    showUndo(context, '$name removed', () {
      final current = plans.byId(plan.id);
      if (current != null) plans.update(current.withPlacement(placement));
    });
  }

  @override
  Widget build(BuildContext context) {
    final plan = context.watch<CollectionCubit<RoomPlan>>().byId(widget.planId);
    if (plan == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.space_dashboard_outlined,
          title: 'This room was deleted',
        ),
      );
    }
    final preferences = context.watch<PreferencesCubit>().state;
    final catalog = watchCatalog(context);
    final issues = plan
        .issues(catalog)
        .where(
          (i) => preferences.warnsWalkways || !i.message.startsWith('Only'),
        )
        .toList();
    final selected = plan.placements
        .where((p) => p.id == _selectedId)
        .firstOrNull;
    final piece = catalog[selected?.furnitureId];
    return Scaffold(
      appBar: AppBar(
        title: Text(plan.name),
        actions: [
          IconButton(
            tooltip: 'Edit room',
            onPressed: () => context.push<void>(RoomFormPage(existing: plan)),
            icon: const Icon(Icons.straighten_rounded),
          ),
          IconButton(
            tooltip: 'Delete room',
            onPressed: () => _delete(plan),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 11,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FloorPlanView(
                plan: plan,
                catalog: catalog,
                selectedId: _selectedId,
                problemIds: {for (final issue in issues) ...issue.placementIds},
                snaps: preferences.snapsToWalls,
                sizeLabel: preferences.length,
                onSelected: (id) => setState(() => _selectedId = id),
                onMoved: (placement) =>
                    _plans.update(plan.withPlacement(placement)),
              ),
            ),
          ),
          Expanded(
            flex: 10,
            child: selected != null && piece != null
                ? SelectionPanel(
                    piece: piece,
                    placement: selected,
                    issues: issues
                        .where((i) => i.placementIds.contains(selected.id))
                        .toList(),
                    onTurn: () => _turn(plan, selected, piece),
                    onFinish: (finish) => _plans.update(
                      plan.withPlacement(selected.copyWith(finish: finish)),
                    ),
                    onRemove: () => _remove(plan, selected, piece.name),
                    onDone: () => setState(() => _selectedId = null),
                  )
                : PlanPanel(
                    plan: plan,
                    issues: issues,
                    onSelected: (id) => setState(() => _selectedId = id),
                    onBuy: () => _buy(plan),
                  ),
          ),
        ],
      ),
    );
  }
}
