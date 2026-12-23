import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/folder.dart';
import '../pages/folder_page.dart';
import 'paper_view.dart';

/// Two-column folders with their newest pages peeking out.
class FolderGrid extends StatelessWidget {
  const FolderGrid({super.key, required this.folders});

  final List<Folder> folders;

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 220,
      mainAxisExtent: 158,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
    ),
    itemCount: folders.length,
    itemBuilder: (_, i) => _FolderCard(folder: folders[i]),
  );
}

class _FolderCard extends StatelessWidget {
  const _FolderCard({required this.folder});

  final Folder folder;

  @override
  Widget build(BuildContext context) {
    final tree = FolderTree(context.watch<CollectionCubit<Folder>>().items);
    final inside = tree.subtreeOf(folder.id);
    final documents =
        context
            .watch<CollectionCubit<ScanDocument>>()
            .items
            .where((d) => d.isVisible && inside.contains(d.folderId))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final color = Color(folder.colorValue);
    final subfolders = inside.length - 1;
    return Semantics(
      button: true,
      label: '${folder.name}, ${documents.length} documents',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push<void>(FolderPage(folderId: folder.id)),
        child: Stack(
          children: [
            // Back of the folder with its tab.
            Positioned(
              top: 8,
              left: 0,
              width: 76,
              height: 40,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color.lerp(color, Colors.black, 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            Positioned.fill(
              top: 20,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color.lerp(color, Colors.black, 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            for (final (i, document) in documents.take(2).indexed)
              Positioned(
                right: 18.0 + i * 46,
                top: 4.0 + i * 7,
                height: 92,
                child: Transform.rotate(
                  angle: 0.05 - i * 0.12,
                  child: PaperView(
                    page: document.pages.first,
                    kind: document.kind,
                  ),
                ),
              ),
            Positioned.fill(
              top: 64,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      folder.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      [
                        documents.length == 1
                            ? '1 document'
                            : '${documents.length} documents',
                        if (subfolders > 0)
                          subfolders == 1 ? '1 folder' : '$subfolders folders',
                      ].join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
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
}
