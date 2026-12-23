import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../../domain/note_query.dart';
import '../widgets/notebook_form.dart';
import 'collection_page.dart';
import 'labels_page.dart';
import 'shelf_page.dart';
import 'templates_page.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<CollectionCubit<Note>>().state.items;
    final labels = labelCounts(notes);
    final templates = context.watch<CollectionCubit<NoteTemplate>>();
    int count(NoteStatus status) =>
        notes.where((n) => n.status == status).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      body: CollectionView<Notebook>(
        builder: (context, notebooks) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            SectionHeader(
              'Notebooks',
              padding: const EdgeInsets.only(bottom: Gap.md),
              actionLabel: 'New',
              onAction: () => context.sheet<void>((_) => const NotebookForm()),
            ),
            if (notebooks.isEmpty)
              const AppCard(
                child: Text('Notebooks keep notes about one subject together.'),
              ),
            for (var i = 0; i < notebooks.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: Gap.md,
                    children: [
                      for (final notebook in notebooks.skip(i).take(2))
                        Expanded(
                          child: _NotebookCover(
                            notebook: notebook,
                            count: notes
                                .where(
                                  (n) =>
                                      n.notebookId == notebook.id &&
                                      n.status == NoteStatus.active,
                                )
                                .length,
                          ),
                        ),
                      if (i + 1 == notebooks.length)
                        const Expanded(child: SizedBox()),
                    ],
                  ),
                ),
              ),
            SectionHeader(
              'Labels',
              actionLabel: labels.isEmpty ? null : 'Manage',
              onAction: () => context.push<void>(const LabelsPage()),
            ),
            if (labels.isEmpty)
              const AppCard(child: Text('Add labels from the menu of a note.')),
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [
                for (final MapEntry(:key, :value) in labels.entries)
                  ActionChip(
                    label: Text('#$key  $value'),
                    onPressed: () =>
                        context.push<void>(CollectionPage(label: key)),
                  ),
              ],
            ),
            const SizedBox(height: Gap.xl),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, (icon, label, count, page)) in [
                    (
                      Icons.dashboard_customize_outlined,
                      'Templates',
                      templates.state.items.length,
                      const TemplatesPage() as Widget,
                    ),
                    (
                      Icons.archive_outlined,
                      'Archive',
                      count(NoteStatus.archived),
                      const ShelfPage(status: NoteStatus.archived),
                    ),
                    (
                      Icons.delete_outline_rounded,
                      'Trash',
                      count(NoteStatus.trashed),
                      const ShelfPage(status: NoteStatus.trashed),
                    ),
                  ].indexed) ...[
                    if (i > 0) const Divider(indent: 16),
                    ListTile(
                      leading: Icon(icon),
                      title: Text(label),
                      trailing: Text(
                        '$count',
                        style: context.text.labelLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      onTap: () => context.push<void>(page),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A notebook drawn as a cover with a spine and an elastic band.
class _NotebookCover extends StatelessWidget {
  const _NotebookCover({required this.notebook, required this.count});

  final Notebook notebook;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = Color(notebook.color);
    final dark = Color.lerp(color, Colors.black, 0.28)!;
    return Material(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          left: Radius.circular(8),
          right: Radius.circular(20),
        ),
      ),
      child: InkWell(
        onTap: () =>
            context.push<void>(CollectionPage(notebookId: notebook.id)),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 14, color: dark),
            ),
            Positioned(
              right: 18,
              top: 0,
              bottom: 0,
              child: Container(width: 5, color: dark.withValues(alpha: 0.55)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 18, 34, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    notebook.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 34),
                  Text(
                    '$count ${count == 1 ? 'note' : 'notes'}',
                    style: context.text.labelLarge?.copyWith(
                      color: Colors.white,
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
