import 'package:flutter/services.dart';
import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/library.dart';
import '../reader_context.dart';
import '../widgets/reading_sheets.dart';
import 'article_page.dart';

class HighlightsPage extends StatefulWidget {
  const HighlightsPage({super.key});

  @override
  State<HighlightsPage> createState() => _HighlightsPageState();
}

class _HighlightsPageState extends State<HighlightsPage> {
  HighlightColor? _color;

  Future<void> _copy(List<Highlight> highlights, List<Article> articles) async {
    await Clipboard.setData(
      ClipboardData(text: highlightsToMarkdown(highlights, articles)),
    );
    if (mounted) context.toast('Highlights copied as Markdown');
  }

  @override
  Widget build(BuildContext context) {
    final articles = context.all<Article>();
    final byId = {for (final a in articles) a.id: a};
    final all = context.all<Highlight>();
    final shown =
        all
            .where(
              (h) =>
                  (_color == null || h.color == _color) &&
                  byId.containsKey(h.articleId),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Highlights'),
        actions: [
          IconButton(
            tooltip: 'Copy as Markdown',
            onPressed: shown.isEmpty ? null : () => _copy(shown, articles),
            icon: const Icon(Icons.copy_all_rounded),
          ),
        ],
      ),
      body: all.isEmpty
          ? const EmptyState(
              icon: Icons.border_color_rounded,
              title: 'No highlights yet',
              message: 'Tap a paragraph while reading to keep it here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                ChoiceChips<HighlightColor?>(
                  values: const [null, ...HighlightColor.values],
                  selected: _color,
                  labelOf: (c) => c?.label ?? 'All (${all.length})',
                  onSelected: (c) => setState(() => _color = c),
                ),
                const SizedBox(height: Gap.lg),
                if (shown.isEmpty)
                  EmptyState(
                    icon: Icons.palette_outlined,
                    title: 'None in ${_color!.label.toLowerCase()}',
                    actionLabel: 'Show all',
                    onAction: () => setState(() => _color = null),
                  ),
                for (final h in shown)
                  _HighlightCard(highlight: h, article: byId[h.articleId]!),
              ],
            ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({required this.highlight, required this.article});

  final Highlight highlight;
  final Article article;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(ArticlePage(articleId: article.id)),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 6, 8),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: highlight.color.color, width: 5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: Gap.sm),
              child: Text(
                highlight.quoteFrom(article),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleLarge?.copyWith(
                  fontSize: 16,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (highlight.note.isNotEmpty) ...[
              const SizedBox(height: Gap.sm),
              Text(highlight.note, style: context.text.titleSmall),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    article.headline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Edit highlight',
                  onPressed: () => context.sheet<void>(
                    (_) => HighlightSheet(
                      article: article,
                      paragraph: highlight.paragraph,
                      existing: highlight,
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
                IconButton(
                  tooltip: 'Delete highlight',
                  onPressed: () =>
                      context.removeWithUndo(highlight, 'Highlight removed'),
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
