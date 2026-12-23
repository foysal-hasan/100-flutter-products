import 'package:flutter/services.dart';
import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/folder.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import '../widgets/document_menu.dart';
import '../widgets/paper_view.dart';
import 'edit_details_page.dart';
import 'folder_page.dart';
import 'page_editor_page.dart';
import 'pages_page.dart';
import 'sign_page.dart';
import 'tag_page.dart';

class DocumentPage extends StatefulWidget {
  const DocumentPage({super.key, required this.documentId});

  final String documentId;

  @override
  State<DocumentPage> createState() => _DocumentPageState();
}

class _DocumentPageState extends State<DocumentPage> {
  final _controller = PageController(viewportFraction: 0.86);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _copyText(ScanDocument document) async {
    await Clipboard.setData(ClipboardData(text: document.text));
    if (mounted) context.toast('Text of all pages copied');
  }

  @override
  Widget build(BuildContext context) {
    final document = context.select(
      (CollectionCubit<ScanDocument> c) =>
          c.state.items.where((d) => d.id == widget.documentId).firstOrNull,
    );
    if (document == null || document.isDeleted) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.delete_outline_rounded,
          title: 'This document is in the bin',
        ),
      );
    }
    final page = _page.clamp(0, document.pages.length - 1);
    return Scaffold(
      appBar: AppBar(
        title: Text(document.title),
        actions: [
          IconButton(
            tooltip: document.isStarred ? 'Remove star' : 'Add star',
            onPressed: () => context.documents.update(
              document.copyWith(isStarred: !document.isStarred),
            ),
            icon: Icon(
              document.isStarred
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              color: document.isStarred ? const Color(0xFFF5A524) : null,
            ),
          ),
          DocumentMenu(document: document),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          Container(
            height: 404,
            margin: const EdgeInsets.only(bottom: 12),
            color: context.colors.primary.withValues(alpha: 0.07),
            child: PageView.builder(
              controller: _controller,
              itemCount: document.pages.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 14),
                child: Center(
                  child: InteractiveViewer(
                    maxScale: 4,
                    child: PaperView(
                      page: document.pages[i],
                      kind: document.kind,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Text(
            'Page ${page + 1} of ${document.pages.length}',
            textAlign: TextAlign.center,
            style: context.text.labelLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _Action(
                icon: Icons.tune_rounded,
                label: 'Adjust',
                onTap: () => context.push<void>(
                  PageEditorPage(document: document, index: page),
                ),
              ),
              _Action(
                icon: Icons.draw_outlined,
                label: 'Sign',
                onTap: () => context.push<void>(
                  SignPage(document: document, index: page),
                ),
              ),
              _Action(
                icon: Icons.auto_awesome_motion_outlined,
                label: 'Pages',
                onTap: () =>
                    context.push<void>(PagesPage(documentId: document.id)),
              ),
              _Action(
                icon: Icons.copy_rounded,
                label: 'Copy text',
                onTap: () => _copyText(document),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: _Details(document: document),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        spacing: 6,
        children: [
          Icon(icon, color: context.colors.primary),
          Text(label, style: context.text.labelMedium),
        ],
      ),
    ),
  );
}

class _Details extends StatelessWidget {
  const _Details({required this.document});

  final ScanDocument document;

  @override
  Widget build(BuildContext context) {
    final tree = FolderTree(context.watch<CollectionCubit<Folder>>().items);
    final path = tree.pathOf(document.folderId);
    final days = document.daysLeft(DateTime.now());
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Details', style: context.text.titleMedium)),
              TextButton(
                onPressed: () =>
                    context.push<void>(EditDetailsPage(document: document)),
                child: const Text('Edit'),
              ),
            ],
          ),
          FactRow(
            'Folder',
            path.isEmpty ? 'None' : path.map((f) => f.name).join(' / '),
            onTap: path.isEmpty
                ? null
                : () => context.push<void>(FolderPage(folderId: path.last.id)),
          ),
          FactRow('Kind', document.kind.label),
          FactRow('Scanned', Fmt.date(document.createdAt)),
          if (document.amountCents case final cents?)
            FactRow('Amount', context.prefs.money(cents)),
          if (days != null)
            FactRow(
              Fmt.date(document.expiresOn!),
              expiryLabel(days),
              color: days < 0
                  ? context.colors.error
                  : days <= context.prefs.warnDays
                  ? readable(context, warnColor)
                  : null,
            ),
          if (document.tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in document.tags)
                  ActionChip(
                    label: Text(tag),
                    onPressed: () => context.push<void>(TagPage(tag: tag)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
