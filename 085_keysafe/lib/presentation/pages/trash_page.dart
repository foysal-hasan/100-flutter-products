import 'package:keysafe/core/core.dart';

import '../../domain/item.dart';
import '../cubits/vault_controller.dart';
import '../widgets/vault_widgets.dart';

/// Deleted items, kept for 30 days.
class TrashPage extends StatefulWidget {
  const TrashPage({super.key});

  @override
  State<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends State<TrashPage> {
  @override
  void initState() {
    super.initState();
    VaultController.of(context).purgeExpired();
  }

  Future<void> _empty(List<VaultItem> items) async {
    final confirmed = await context.confirm(
      title: 'Empty the trash?',
      message: '${items.length} items are deleted for good.',
      action: 'Delete',
    );
    if (!confirmed || !mounted) return;
    final controller = VaultController.of(context);
    items.forEach(controller.deleteForever);
  }

  Future<void> _delete(VaultItem item) async {
    final confirmed = await context.confirm(
      title: 'Delete ${item.title} for good?',
      message: 'This cannot be undone.',
      action: 'Delete',
    );
    if (confirmed && mounted) VaultController.of(context).deleteForever(item);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final items =
        context
            .watch<CollectionCubit<VaultItem>>()
            .items
            .where((i) => i.isInTrash)
            .toList()
          ..sort((a, b) => a.daysLeft(now).compareTo(b.daysLeft(now)));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trash'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () => _empty(items),
              child: const Text('Empty'),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.delete_outline_rounded,
              title: 'The trash is empty',
              message: 'Deleted items wait here for 30 days.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final item = items[i];
                final days = item.daysLeft(now);
                return AppCard(
                  padding: const EdgeInsets.fromLTRB(14, 12, 6, 4),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconBadge(
                            kindIcon(item.kind),
                            color: kindColor(item.kind),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: context.text.titleMedium,
                                ),
                                Text(
                                  '$days ${days == 1 ? 'day' : 'days'} left',
                                  style: context.text.bodyMedium?.copyWith(
                                    color: days <= 7
                                        ? context.colors.error
                                        : context.colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: context.colors.error,
                            ),
                            onPressed: () => _delete(item),
                            child: const Text('Delete'),
                          ),
                          TextButton(
                            onPressed: () =>
                                VaultController.of(context).restore(item),
                            child: const Text('Restore'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
