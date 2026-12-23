import 'package:nestling/core/core.dart';

import '../../domain/floor_plan.dart';
import '../../domain/furniture.dart';
import '../home_desk.dart';
import '../pages/room_editor_page.dart';
import '../pages/room_form_page.dart';
import 'home_widgets.dart';

/// Picks the room a piece goes to and opens it with the piece in place.
class PlanSheet extends StatelessWidget {
  const PlanSheet({super.key, required this.piece, required this.finish});

  final Furniture piece;
  final String finish;

  Future<void> _place(BuildContext context, RoomPlan plan) async {
    final plans = context.read<CollectionCubit<RoomPlan>>();
    final navigator = Navigator.of(context);
    final catalog = {
      for (final item in context.read<CollectionCubit<Furniture>>().items)
        item.id: item,
    };
    final id = newId();
    final spot = plan.findSpot(piece, finish, catalog, id: id);
    final placement = plan.settle(
      spot ??
          Placement(
            id: id,
            furnitureId: piece.id,
            finish: finish,
            x: plan.widthCm / 2,
            y: plan.depthCm / 2,
          ),
      piece,
      snaps: spot == null,
    );
    if (!await plans.update(plan.withPlacement(placement))) return;
    navigator.pop();
    await navigator.push<void>(
      MaterialPageRoute(
        builder: (_) => RoomEditorPage(planId: plan.id, selectedId: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = watchCatalog(context);
    final plans = context.watch<CollectionCubit<RoomPlan>>().items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Where should it go?', style: context.text.titleLarge),
        const SizedBox(height: Gap.lg),
        for (final plan in plans)
          () {
            final hasSpace =
                plan.findSpot(piece, finish, catalog, id: 'probe') != null;
            return ChoiceTile(
              title: plan.name,
              detail: hasSpace
                  ? 'There is a free spot for it'
                  : 'Only by moving something',
              isSelected: false,
              onTap: () => _place(context, plan),
            );
          }(),
        OutlinedButton(
          onPressed: () {
            context
              ..pop<void>()
              ..push<void>(const RoomFormPage());
          },
          child: const Text('Measure a new room'),
        ),
      ],
    );
  }
}
