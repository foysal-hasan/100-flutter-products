import 'package:campnest/core/core.dart';

import '../../domain/packing.dart';
import 'gear_page.dart';

/// Items copied into every new packing list.
class EssentialsPage extends StatelessWidget {
  const EssentialsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context
        .watch<CollectionCubit<GearItem>>()
        .items
        .where((g) => g.isEssential)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Your essentials')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_essential',
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.onPrimary,
        onPressed: () => context.sheet<void>((_) => const GearForm()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add item'),
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.checklist_rounded,
              title: 'No essentials',
              message: 'Add what you bring on every trip.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              children: [
                Text(
                  'Changes apply to lists you create from now on.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                for (final group in gearGroups)
                  if (items.any((g) => g.group == group)) ...[
                    SectionHeader(
                      group,
                      padding: const EdgeInsets.only(top: 20, bottom: 8),
                    ),
                    Card(
                      child: Column(
                        children: [
                          for (final item in items.where(
                            (g) => g.group == group,
                          ))
                            ListTile(
                              title: Text(item.name),
                              trailing: IconButton(
                                tooltip: 'Remove ${item.name}',
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () => removeGear(context, item),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
              ],
            ),
    );
  }
}
