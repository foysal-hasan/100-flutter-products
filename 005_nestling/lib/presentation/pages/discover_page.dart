import 'package:nestling/core/core.dart';

import '../../domain/floor_plan.dart';
import '../../domain/furniture.dart';
import '../home_desk.dart';
import '../widgets/floor_plan_view.dart';
import '../widgets/home_widgets.dart';
import '../widgets/room_scene.dart';
import 'catalog_page.dart';
import 'room_editor_page.dart';
import 'samples_page.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 20,
      title: const Text('nestling'),
      actions: const [InboxButton(), SizedBox(width: 8)],
    ),
    body: CollectionView<Furniture>(
      builder: (context, pieces) {
        final ready = pieces
            .where((p) => p.leadDays == 0 && !p.kind.isFlat)
            .take(8)
            .toList();
        final plan = context
            .watch<CollectionCubit<RoomPlan>>()
            .items
            .where((p) => p.placements.isNotEmpty)
            .firstOrNull;
        return ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 28),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Which room are we making home?',
                    style: context.text.headlineSmall,
                  ),
                  const SizedBox(height: Gap.lg),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    onTap: () => context.push<void>(const CatalogPage()),
                    child: Row(
                      spacing: 10,
                      children: [
                        Icon(
                          Icons.search_rounded,
                          color: context.colors.onSurfaceVariant,
                        ),
                        Expanded(
                          child: Text(
                            'Search sofas, oak, linen',
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gap.lg),
                  for (final room in {for (final piece in pieces) piece.room})
                    _RoomCard(
                      room,
                      pieces.where((p) => p.room == room).toList(),
                    ),
                ],
              ),
            ),
            if (plan != null) _PlanTeaser(plan),
            const SectionHeader(
              'At home this week',
              padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
            ),
            SizedBox(
              height: 232,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: ready.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, index) =>
                    SizedBox(width: 170, child: PieceCard(ready[index])),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: AppCard(
                onTap: () => context.push<void>(const SamplesPage()),
                child: Row(
                  spacing: Gap.md,
                  children: [
                    Icon(Icons.palette_outlined, color: context.colors.primary),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Unsure about a colour?',
                            style: context.text.titleSmall,
                          ),
                          const Text('Five fabric and wood samples, free'),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _RoomCard extends StatelessWidget {
  const _RoomCard(this.room, this.pieces);

  final String room;
  final List<Furniture> pieces;

  /// A believable corner: the room's main pieces next to each other.
  static const _scenes = {
    'Living room': ['f14', 'f4', 'f1', 'f3'],
    'Bedroom': ['f16', 'f6', 'f5', 'f7'],
    'Dining room': ['f10', 'f8', 'f9'],
    'Study': ['f12', 'f11', 'f18'],
  };

  @override
  Widget build(BuildContext context) {
    final byId = {for (final piece in pieces) piece.id: piece};
    final scene = [
      for (final id in _scenes[room] ?? const <String>[]) ?byId[id],
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push<void>(
          CatalogPage(initial: FurnitureFilter(room: room)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 158,
              child: RoomScene(scene.isEmpty ? pieces.take(3).toList() : scene),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
              child: Row(
                children: [
                  Expanded(child: Text(room, style: context.text.titleMedium)),
                  Text(
                    '${pieces.length} pieces',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanTeaser extends StatelessWidget {
  const _PlanTeaser(this.plan);

  final RoomPlan plan;

  @override
  Widget build(BuildContext context) {
    final catalog = watchCatalog(context);
    final left = plan.budget - plan.spent(catalog);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        onTap: () => context.push<void>(RoomEditorPage(planId: plan.id)),
        child: Row(
          spacing: 14,
          children: [
            SizedBox(
              width: 104,
              height: 88,
              child: FloorPlanView(plan: plan, catalog: catalog),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Continue your ${plan.name.toLowerCase()}',
                    style: context.text.titleSmall,
                  ),
                  Text(
                    left >= 0
                        ? '${Fmt.money(left, decimals: 0)} left in the budget'
                        : '${Fmt.money(-left, decimals: 0)} over budget',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
