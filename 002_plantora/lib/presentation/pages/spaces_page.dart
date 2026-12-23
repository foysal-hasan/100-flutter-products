import 'package:plantora/core/core.dart';

import '../../domain/garden.dart';
import '../../domain/space.dart';
import '../widgets/space_form.dart';

/// Rooms and windows with their light and humidity.
class SpacesPage extends StatelessWidget {
  const SpacesPage({super.key});

  Future<void> _delete(BuildContext context, Space space, int plants) async {
    final spaces = context.read<CollectionCubit<Space>>();
    if (plants > 0) {
      context.toast('Move its $plants plants first');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    if (!await spaces.remove(space.id)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${space.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => spaces.add(space),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final garden = context.watch<CollectionCubit<GardenPlant>>().items;
    return Scaffold(
      appBar: AppBar(title: const Text('Spaces')),
      body: CollectionView<Space>(
        empty: const EmptyState(
          icon: Icons.window_outlined,
          title: 'No spaces yet',
          message: 'Describe a window or a room to get placement advice.',
        ),
        builder: (context, spaces) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          itemCount: spaces.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
          itemBuilder: (context, index) {
            final space = spaces[index];
            final plants = garden.where((p) => p.spaceId == space.id).toList();
            return AppCard(
              onTap: () =>
                  context.sheet<void>((_) => SpaceForm(existing: space)),
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
              child: Row(
                spacing: Gap.md,
                children: [
                  Icon(switch (space.light) {
                    1 => Icons.nights_stay_outlined,
                    2 => Icons.wb_cloudy_outlined,
                    _ => Icons.wb_sunny_outlined,
                  }, color: context.colors.tertiary),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(space.name, style: context.text.titleMedium),
                        Text(
                          space.summary,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        if (plants.isNotEmpty)
                          Text(
                            plants.map((p) => p.nickname).join(', '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyMedium,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove ${space.name}',
                    onPressed: () => _delete(context, space, plants.length),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: () => context.sheet<void>((_) => const SpaceForm()),
          child: const Text('Add space'),
        ),
      ),
    );
  }
}
