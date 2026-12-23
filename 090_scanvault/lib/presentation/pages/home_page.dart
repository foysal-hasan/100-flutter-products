import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/insights.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import '../widgets/document_list.dart';
import '../widgets/paper_view.dart';
import '../widgets/scan_button.dart';
import 'camera_page.dart';
import 'document_page.dart';
import 'inbox_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    return Scaffold(
      appBar: AppBar(
        title: const Text('ScanVault'),
        actions: [
          IconButton(
            tooltip: prefs.isGrid ? 'Show as list' : 'Show as grid',
            onPressed: () => context.read<PrefsCubit>().save(
              prefs.copyWith(isGrid: !prefs.isGrid),
            ),
            icon: Icon(
              prefs.isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded,
            ),
          ),
          const InboxButton(),
        ],
      ),
      floatingActionButton: const ScanButton(heroTag: 'home_scan'),
      body: CollectionView<ScanDocument>(
        builder: (context, all) {
          final visible = all.where((d) => d.isVisible).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          if (visible.isEmpty) {
            return EmptyState(
              icon: Icons.document_scanner_outlined,
              title: 'Your first scan is waiting',
              message: 'Receipts, contracts, cards: find them by any word.',
              actionLabel: 'Scan a page',
              onAction: () => context.push<void>(const CameraPage()),
            );
          }
          final starred = visible.where((d) => d.isStarred).toList();
          final due = expiring(
            visible,
            DateTime.now(),
            warnDays: prefs.warnDays,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              if (due.isNotEmpty) _ExpiryCard(documents: due),
              if (starred.isNotEmpty) ...[
                const SectionHeader(
                  'Starred',
                  padding: EdgeInsets.only(top: 20, bottom: 12),
                ),
                SizedBox(
                  height: 148,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    itemCount: starred.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    itemBuilder: (_, i) => _StarredTile(document: starred[i]),
                  ),
                ),
              ],
              SectionHeader(
                'Recent',
                actionLabel: 'All folders',
                onAction: () => AppShell.goTo(context, 1),
              ),
              DocumentList(documents: visible.take(8).toList()),
            ],
          );
        },
      ),
    );
  }
}

class _ExpiryCard extends StatelessWidget {
  const _ExpiryCard({required this.documents});

  final List<ScanDocument> documents;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final tone = readable(context, warnColor);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Check these dates', style: context.text.titleMedium),
          for (final document in documents.take(3))
            InkWell(
              onTap: () =>
                  context.push<void>(DocumentPage(documentId: document.id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Icon(kindIcon(document.kind), size: 20, color: tone),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        document.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      expiryLabel(document.daysLeft(now)!),
                      style: context.text.labelLarge?.copyWith(
                        color: document.daysLeft(now)! < 0
                            ? context.colors.error
                            : tone,
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, size: 20),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StarredTile extends StatelessWidget {
  const _StarredTile({required this.document});

  final ScanDocument document;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: () => context.push<void>(DocumentPage(documentId: document.id)),
    child: SizedBox(
      width: 92,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 122,
            child: PaperView(page: document.pages.first, kind: document.kind),
          ),
          const SizedBox(height: 6),
          Text(
            document.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelMedium,
          ),
        ],
      ),
    ),
  );
}
