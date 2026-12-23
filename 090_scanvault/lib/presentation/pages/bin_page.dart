import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import '../widgets/document_list.dart';

class BinPage extends StatelessWidget {
  const BinPage({super.key});

  Future<void> _empty(BuildContext context, List<ScanDocument> items) async {
    final cubit = context.documents;
    final confirmed = await context.confirm(
      title: 'Empty the bin?',
      message:
          '${items.length} ${items.length == 1 ? 'document is' : 'documents are'} '
          'deleted for good.',
      action: 'Empty bin',
    );
    if (!confirmed) return;
    for (final item in items) {
      await cubit.remove(item.id);
    }
  }

  void _restore(BuildContext context, ScanDocument document) {
    context.documents.update(document.copyWith(deletedAt: () => null));
    context.toast('${document.title} restored');
  }

  @override
  Widget build(BuildContext context) {
    final retention = context.prefs.retentionDays;
    final now = DateTime.now();
    final items =
        context
            .watch<CollectionCubit<ScanDocument>>()
            .items
            .where((d) => d.isDeleted)
            .toList()
          ..sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bin'),
        actions: [
          TextButton(
            onPressed: items.isEmpty ? null : () => _empty(context, items),
            child: const Text('Empty bin'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.delete_outline_rounded,
              title: 'The bin is empty',
              message: 'Deleted documents wait here before they are gone.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Text(
                  'Documents are removed for good after $retention days.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Column(
                    children: [
                      for (final (i, document) in items.indexed) ...[
                        if (i > 0) const Divider(indent: 72),
                        DocumentTile(
                          document: document,
                          onTap: () => _restore(context, document),
                          subtitle: Text(switch (document.daysInBin(
                            now,
                            retention,
                          )) {
                            0 => 'Removed today',
                            1 => '1 day left',
                            final days => '$days days left',
                          }),
                          trailing: TextButton(
                            onPressed: () => _restore(context, document),
                            child: const Text('Restore'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
