import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../../domain/note_query.dart';
import '../widgets/name_sheet.dart';
import '../widgets/note_actions.dart';
import 'collection_page.dart';

/// Rename, merge and delete labels across all notes.
class LabelsPage extends StatelessWidget {
  const LabelsPage({super.key});

  Future<void> _apply(
    BuildContext context,
    String from,
    String? to,
    String message,
  ) async {
    final cubit = context.read<CollectionCubit<Note>>();
    final before = cubit.items.where((n) => n.labels.contains(from)).toList();
    context.undoToast(message, () async {
      for (final note in before) {
        await cubit.update(note);
      }
    });
    for (final note in relabel(cubit.items, from, to)) {
      await cubit.update(note);
    }
  }

  Future<void> _rename(
    BuildContext context,
    String label,
    Iterable<String> all,
  ) async {
    final name = await context.sheet<String>(
      (_) => NameSheet(
        title: 'Rename label',
        initial: label,
        helper: 'Use the name of another label to merge them.',
      ),
    );
    if (name == null || name == label || !context.mounted) return;
    final merged = all.contains(name);
    await _apply(
      context,
      label,
      name,
      merged ? 'Merged into #$name' : 'Renamed to #$name',
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Labels')),
    body: CollectionView<Note>(
      builder: (context, notes) {
        final labels = labelCounts(notes);
        if (labels.isEmpty) {
          return const EmptyState(
            icon: Icons.tag_rounded,
            title: 'No labels yet',
            message: 'Add labels from the menu of a note.',
          );
        }
        final most = labels.values.reduce((a, b) => a > b ? a : b);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            for (final MapEntry(:key, :value) in labels.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: AppCard(
                  padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
                  onTap: () => context.push<void>(CollectionPage(label: key)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('#$key', style: context.text.titleMedium),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: value / most,
                              minHeight: 4,
                              borderRadius: BorderRadius.circular(4),
                              backgroundColor: context.colors.outlineVariant,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Gap.lg),
                      Text('$value', style: context.text.titleSmall),
                      IconButton(
                        tooltip: 'Rename $key',
                        onPressed: () => _rename(context, key, labels.keys),
                        icon: const Icon(Icons.edit_outlined, size: 20),
                      ),
                      IconButton(
                        tooltip: 'Delete $key',
                        onPressed: () =>
                            _apply(context, key, null, 'Removed #$key'),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                        ),
                      ),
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
