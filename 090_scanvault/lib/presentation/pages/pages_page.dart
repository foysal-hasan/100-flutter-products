import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../widgets/common.dart';
import '../widgets/paper_view.dart';
import 'camera_page.dart';
import 'page_editor_page.dart';

/// Reorders, adds, removes and splits the pages of a document.
class PagesPage extends StatelessWidget {
  const PagesPage({super.key, required this.documentId});

  final String documentId;

  Future<void> _append(BuildContext context, ScanDocument document) async {
    final cubit = context.documents;
    final pages = await context.push<List<DocPage>>(
      const CameraPage(isAppending: true),
    );
    if (pages == null || pages.isEmpty) return;
    cubit.update(document.copyWith(pages: [...document.pages, ...pages]));
  }

  void _reorder(BuildContext context, ScanDocument document, int from, int to) {
    final pages = [...document.pages];
    final page = pages.removeAt(from);
    pages.insert(to, page);
    context.documents.update(document.copyWith(pages: pages));
  }

  void _remove(BuildContext context, ScanDocument document, int index) {
    final cubit = context.documents;
    cubit.update(
      document.copyWith(pages: [...document.pages]..removeAt(index)),
    );
    context.undoable('Page ${index + 1} removed', () => cubit.update(document));
  }

  Future<void> _split(
    BuildContext context,
    ScanDocument document,
    int at,
  ) async {
    final cubit = context.documents;
    final (first, second) = splitDocument(
      document,
      at,
      newId: newId(),
      now: DateTime.now(),
    );
    if (!await cubit.update(first) || !await cubit.add(second)) return;
    if (context.mounted) {
      context.toast('${pagesLabel(second.pages.length)} moved to a new file');
    }
  }

  @override
  Widget build(BuildContext context) {
    final document = context.select(
      (CollectionCubit<ScanDocument> c) =>
          c.state.items.where((d) => d.id == documentId).firstOrNull,
    );
    if (document == null) return const Scaffold();
    final count = document.pages.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(pagesLabel(count)),
        actions: [
          TextButton.icon(
            onPressed: () => _append(context, document),
            icon: const Icon(Icons.add_a_photo_outlined, size: 19),
            label: const Text('Add'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        buildDefaultDragHandles: false,
        header: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Drag to change the order.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        itemCount: count,
        onReorderItem: (from, to) => _reorder(context, document, from, to),
        itemBuilder: (context, i) => Padding(
          key: ValueKey('page_${document.pages[i].hashCode}_$i'),
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            onTap: () => context.push<void>(
              PageEditorPage(document: document, index: i),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 66,
                  height: 88,
                  child: Center(
                    child: PaperView(
                      page: document.pages[i],
                      kind: document.kind,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Page ${i + 1}', style: context.text.titleMedium),
                      Text(
                        [
                          document.pages[i].filter.label,
                          if (document.pages[i].stamps.isNotEmpty) 'signed',
                        ].join(', '),
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<VoidCallback>(
                  tooltip: 'Page options',
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      enabled: i > 0,
                      value: () => _split(context, document, i),
                      child: const Text('Split from here'),
                    ),
                    PopupMenuItem(
                      enabled: count > 1,
                      value: () => _remove(context, document, i),
                      child: const Text('Remove page'),
                    ),
                  ],
                ),
                ReorderableDragStartListener(
                  index: i,
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Icon(Icons.drag_handle_rounded),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
