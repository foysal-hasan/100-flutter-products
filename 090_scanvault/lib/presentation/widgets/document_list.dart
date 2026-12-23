import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/document_page.dart';
import 'common.dart';
import 'paper_view.dart';

/// Documents as a grid or a list, following the user's preference. Give
/// [selected] and [onToggle] to allow picking several.
class DocumentList extends StatelessWidget {
  const DocumentList({
    super.key,
    required this.documents,
    this.selected = const {},
    this.onToggle,
  });

  final List<ScanDocument> documents;
  final Set<String> selected;
  final ValueChanged<ScanDocument>? onToggle;

  void _tap(BuildContext context, ScanDocument document) =>
      selected.isNotEmpty && onToggle != null
      ? onToggle!(document)
      : context.push<void>(DocumentPage(documentId: document.id));

  @override
  Widget build(BuildContext context) {
    if (!context.prefs.isGrid) {
      return Card(
        child: Column(
          children: [
            for (final (i, document) in documents.indexed) ...[
              if (i > 0) const Divider(indent: 72),
              DocumentTile(
                document: document,
                isSelected: selected.contains(document.id),
                onTap: () => _tap(context, document),
                onLongPress: onToggle == null
                    ? null
                    : () => onToggle!(document),
              ),
            ],
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final columns = (box.maxWidth / 190).ceil().clamp(2, 5);
        final width = (box.maxWidth - (columns - 1) * 12) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: 14,
          children: [
            for (final document in documents)
              SizedBox(
                width: width - 0.01,
                child: DocumentTileLarge(
                  document: document,
                  isSelected: selected.contains(document.id),
                  onTap: () => _tap(context, document),
                  onLongPress: onToggle == null
                      ? null
                      : () => onToggle!(document),
                ),
              ),
          ],
        );
      },
    );
  }
}

class DocumentTile extends StatelessWidget {
  const DocumentTile({
    super.key,
    required this.document,
    required this.onTap,
    this.onLongPress,
    this.isSelected = false,
    this.subtitle,
    this.trailing,
  });

  final ScanDocument document;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isSelected;
  final Widget? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
    selected: isSelected,
    selectedTileColor: context.colors.primary.withValues(alpha: 0.10),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    leading: SizedBox(
      width: 42,
      height: 52,
      child: isSelected
          ? Icon(Icons.check_circle_rounded, color: context.colors.primary)
          : Center(
              child: PaperView(page: document.pages.first, kind: document.kind),
            ),
    ),
    title: Text(document.title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle:
        subtitle ??
        Text(
          '${document.kind.label}, ${pagesLabel(document.pages.length)}, '
          '${Fmt.dayMonth(document.createdAt)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
    trailing:
        trailing ??
        (document.isStarred
            ? const Icon(Icons.star_rounded, color: Color(0xFFF5A524), size: 20)
            : null),
    onTap: onTap,
    onLongPress: onLongPress,
  );
}

class DocumentTileLarge extends StatelessWidget {
  const DocumentTileLarge({
    super.key,
    required this.document,
    required this.onTap,
    this.onLongPress,
    this.isSelected = false,
  });

  final ScanDocument document;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isSelected;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    onLongPress: onLongPress,
    borderRadius: BorderRadius.circular(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 168,
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.colors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: isSelected
                ? Border.all(color: context.colors.primary, width: 2.5)
                : null,
          ),
          child: Stack(
            children: [
              Center(
                child: PaperView(
                  page: document.pages.first,
                  kind: document.kind,
                ),
              ),
              if (isSelected)
                Align(
                  alignment: Alignment.topRight,
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: context.colors.primary,
                  ),
                )
              else if (document.pages.length > 1)
                Align(
                  alignment: Alignment.bottomRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${document.pages.length}',
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.onPrimary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                document.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
            ),
            if (document.isStarred)
              const Icon(
                Icons.star_rounded,
                color: Color(0xFFF5A524),
                size: 17,
              ),
          ],
        ),
        Text(
          '${document.kind.label}, ${Fmt.dayMonth(document.createdAt)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
