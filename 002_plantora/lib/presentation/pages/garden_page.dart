import 'package:plantora/core/core.dart';

import '../../domain/garden.dart';
import '../../domain/space.dart';
import '../garden_desk.dart';
import '../widgets/account_actions.dart';
import '../widgets/plant_shelf.dart';
import '../widgets/task_tile.dart';
import 'garden_plant_form_page.dart';
import 'garden_plant_page.dart';
import 'spaces_page.dart';

/// Every plant at home, by space.
class GardenPage extends StatefulWidget {
  const GardenPage({super.key});

  @override
  State<GardenPage> createState() => _GardenPageState();
}

class _GardenPageState extends State<GardenPage> {
  String? _spaceId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 20,
      title: const Text('My garden'),
      actions: const [AccountActions()],
    ),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'add_plant',
      onPressed: () => context.push<void>(const GardenPlantFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add plant'),
    ),
    body: CollectionView<GardenPlant>(
      empty: const EmptyState(
        icon: Icons.yard_outlined,
        title: 'No plants yet',
        message: 'Add one you own, or pick one in the shop.',
      ),
      builder: (context, plants) {
        final now = DateTime.now();
        final schedule = watchSchedule(context);
        final spaces = context.watch<CollectionCubit<Space>>().items;
        final shown = _spaceId == null
            ? plants
            : plants.where((p) => p.spaceId == _spaceId).toList();
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: ChoiceChips<String?>(
                      padding: const EdgeInsets.fromLTRB(20, 4, 8, 8),
                      values: [null, for (final space in spaces) space.id],
                      selected: _spaceId,
                      labelOf: (id) => id == null
                          ? 'All ${plants.length}'
                          : spaces.firstWhere((s) => s.id == id).name,
                      onSelected: (id) => setState(() => _spaceId = id),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Manage spaces',
                    onPressed: () => context.push<void>(const SpacesPage()),
                    icon: const Icon(Icons.edit_location_alt_outlined),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            if (shown.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.window_outlined,
                  title: 'This space is empty',
                  message: 'Move a plant here from its page.',
                  actionLabel: 'Show all plants',
                  onAction: () => setState(() => _spaceId = null),
                ),
              )
            else
              ShelfList([
                for (final plant in shown)
                  if (schedule.speciesOf(plant) case final species?)
                    () {
                      final due = schedule.dueOn(plant, CareKind.water)!;
                      final task = schedule.tasks([plant]).first;
                      final days = task.daysLeft(now);
                      return ShelfItem(
                        species: species,
                        title: plant.nickname,
                        subtitle: days <= 0
                            ? '${task.kind.label}, ${dueLabel(days).toLowerCase()}'
                            : 'Water ${Fmt.weekday(due)}',
                        isUrgent: days <= 0,
                        onTap: () => context.push<void>(
                          GardenPlantPage(plantId: plant.id),
                        ),
                      );
                    }(),
              ]),
            const SliverToBoxAdapter(child: SizedBox(height: 72)),
          ],
        );
      },
    ),
  );
}
