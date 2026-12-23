import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/library.dart';
import '../pages/reporter_page.dart';
import '../reader_context.dart';
import 'article_widgets.dart';
import 'reading_sheets.dart';

class ArticleHeader extends StatelessWidget {
  const ArticleHeader(this.article, {super.key});

  final Article article;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Kicker(article),
      const SizedBox(height: Gap.sm),
      Text(
        article.headline,
        style: context.text.headlineLarge?.copyWith(height: 1.15),
      ),
      const SizedBox(height: Gap.md),
      Text(
        article.summary,
        style: context.text.titleMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(height: Gap.md),
      InkWell(
        onTap: () => context.push<void>(ReporterPage(name: article.author)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Avatar(article.author, size: 40),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(article.author, style: context.text.titleSmall),
                    Text(
                      '${Fmt.date(article.publishedAt)} · '
                      '${article.readingMinutes} min read',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
      const SizedBox(height: Gap.md),
      SizedBox(height: 190, child: ArticleArt(article)),
      if (article.keyPoints.isNotEmpty) ...[
        const SizedBox(height: Gap.lg),
        KeyPoints(article),
      ],
      const SizedBox(height: Gap.xl),
    ],
  );
}

class KeyPoints extends StatelessWidget {
  const KeyPoints(this.article, {super.key});

  final Article article;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
    decoration: BoxDecoration(
      border: Border(
        left: BorderSide(color: article.category.tint(context), width: 3),
      ),
      color: article.category.tint(context).withValues(alpha: .07),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('In brief', style: context.text.labelLarge),
        const SizedBox(height: 6),
        for (final point in article.keyPoints)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(point, style: context.text.bodyMedium),
          ),
      ],
    ),
  );
}

class ArticleBody extends StatelessWidget {
  const ArticleBody(this.article, {super.key});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final highlights = {
      for (final h in context.all<Highlight>())
        if (h.articleId == article.id) h.paragraph: h,
    };
    final style = context.text.bodyLarge?.copyWith(
      fontSize: prefs.textSize,
      height: 1.6,
      fontFamily: prefs.serifBody ? BrandFont.playfairDisplay.family : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, paragraph) in article.paragraphs.indexed)
          _Paragraph(
            highlight: highlights[i],
            onTap: () => context.sheet<void>(
              (_) => HighlightSheet(
                article: article,
                paragraph: i,
                existing: highlights[i],
              ),
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  if (i == 0 && article.place.isNotEmpty)
                    TextSpan(
                      text: '${article.place.toUpperCase()}  ',
                      style: style?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: prefs.textSize * .78,
                        letterSpacing: .8,
                      ),
                    ),
                  TextSpan(text: paragraph),
                ],
              ),
              style: style,
            ),
          ),
        Text(
          'Tap a paragraph to highlight it or add a note.',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.lg),
      ],
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph({
    required this.child,
    required this.onTap,
    required this.highlight,
  });

  final Widget child;
  final VoidCallback onTap;
  final Highlight? highlight;

  @override
  Widget build(BuildContext context) {
    final mark = highlight;
    return Semantics(
      button: true,
      hint: 'Highlight or add a note',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: Gap.lg),
          padding: mark == null
              ? EdgeInsets.zero
              : const EdgeInsets.fromLTRB(12, 8, 8, 8),
          decoration: mark == null
              ? null
              : BoxDecoration(
                  color: mark.color.color.withValues(alpha: .2),
                  border: Border(
                    left: BorderSide(color: mark.color.color, width: 4),
                  ),
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              child,
              if (mark != null && mark.note.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.sm),
                  child: Row(
                    children: [
                      const Icon(Icons.edit_note_rounded, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(mark.note, style: context.text.titleSmall),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
