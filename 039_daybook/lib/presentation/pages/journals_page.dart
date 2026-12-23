import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../diary_context.dart';
import '../widgets/journal_form.dart';
import 'reader_page.dart';

/// Journals shown as book covers.
class JournalsPage extends StatelessWidget {
  const JournalsPage({super.key});

  Future<void> _delete(BuildContext context, Journal journal) async {
    final journals = context.read<CollectionCubit<Journal>>();
    final entries = context.read<CollectionCubit<DiaryEntry>>();
    final others = journals.items.where((j) => j.id != journal.id).toList();
    if (others.isEmpty) return context.toast('Keep at least one journal');
    final own = entries.items.where((e) => e.journalId == journal.id).toList();
    final target = others.first;
    final ok = await context.confirm(
      title: 'Delete ${journal.name}?',
      message: own.isEmpty
          ? null
          : 'Its ${countLabel(own.length, 'entry', 'entries')} move to '
                '${target.name}.',
      action: 'Delete',
    );
    if (!ok) return;
    for (final e in own) {
      if (!await entries.update(e.copyWith(journalId: target.id))) return;
    }
    await journals.remove(journal.id);
  }

  @override
  Widget build(BuildContext context) {
    final entries = context.watchEntries();
    return Scaffold(
      appBar: AppBar(title: const Text('Journals')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'journal',
        onPressed: () => context.sheet<void>((_) => const JournalForm()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New journal'),
      ),
      body: CollectionView<Journal>(
        builder: (context, journals) => GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisExtent: 220,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
          ),
          itemCount: journals.length,
          itemBuilder: (context, i) {
            final journal = journals[i];
            final own = entries.where((e) => e.journalId == journal.id);
            return _Cover(
              journal: journal,
              count: own.length,
              onTap: () =>
                  context.push<void>(ReaderPage(journalId: journal.id)),
              onEdit: () =>
                  context.sheet<void>((_) => JournalForm(journal: journal)),
              onDelete: () => _delete(context, journal),
            );
          },
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({
    required this.journal,
    required this.count,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Journal journal;
  final int count;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Material(
    color: Color(journal.color),
    borderRadius: const BorderRadius.horizontal(
      left: Radius.circular(4),
      right: Radius.circular(12),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 14, color: Colors.black.withValues(alpha: 0.18)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 4, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: PopupMenuButton<VoidCallback>(
                      tooltip: 'Options for ${journal.name}',
                      iconColor: Colors.white,
                      onSelected: (action) => action(),
                      itemBuilder: (_) => [
                        PopupMenuItem(value: onEdit, child: const Text('Edit')),
                        PopupMenuItem(
                          value: onDelete,
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    journal.name,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.headlineSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    countLabel(count, 'entry', 'entries'),
                    style: context.text.bodySmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
