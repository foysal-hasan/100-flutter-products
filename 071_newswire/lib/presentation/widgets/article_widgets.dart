import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../pages/article_page.dart';
import '../reader_context.dart';
import 'story_art.dart';

extension CategoryStyle on NewsCategory {
  Color get color => switch (this) {
    NewsCategory.world => const Color(0xFF1E3A5F),
    NewsCategory.business => const Color(0xFF14746F),
    NewsCategory.science => const Color(0xFF5B4B9A),
    NewsCategory.technology => const Color(0xFF2F5DA8),
    NewsCategory.culture => const Color(0xFFA8472F),
    NewsCategory.sport => const Color(0xFF3F7D3A),
  };

  /// Readable as text on the current background.
  Color tint(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light
      ? color
      : HSLColor.fromColor(color).withLightness(.72).toColor();

  IconData get icon => switch (this) {
    NewsCategory.world => Icons.public_rounded,
    NewsCategory.business => Icons.trending_up_rounded,
    NewsCategory.science => Icons.science_outlined,
    NewsCategory.technology => Icons.memory_rounded,
    NewsCategory.culture => Icons.theater_comedy_outlined,
    NewsCategory.sport => Icons.emoji_events_outlined,
  };
}

class ArticleArt extends StatelessWidget {
  const ArticleArt(this.article, {super.key});

  final Article article;

  @override
  Widget build(BuildContext context) => StoryArt(
    category: article.category,
    color: article.category.color,
    seed: int.tryParse(article.id.substring(1)) ?? article.id.length,
  );
}

class Kicker extends StatelessWidget {
  const Kicker(this.article, {super.key});

  final Article article;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (article.isBreaking) ...[
        Container(
          color: context.colors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          child: Text(
            'BREAKING',
            style: context.text.labelSmall?.copyWith(
              fontSize: 10,
              color: context.colors.onPrimary,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(width: Gap.sm),
      ],
      Flexible(
        child: Text(
          article.category.label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.labelSmall?.copyWith(
            color: article.category.tint(context),
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      ),
    ],
  );
}

class BookmarkButton extends StatelessWidget {
  const BookmarkButton(this.article, {super.key});

  final Article article;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: article.isSaved ? 'Remove bookmark' : 'Save article',
    onPressed: () => context.store<Article>().update(
      article.copyWith(isSaved: !article.isSaved),
    ),
    icon: Icon(
      article.isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
      color: article.isSaved ? context.colors.primary : null,
    ),
  );
}

/// Story in a list. [reason] explains a recommendation.
class ArticleRow extends StatelessWidget {
  const ArticleRow(this.article, {super.key, this.reason, this.trailing});

  final Article article;
  final String? reason;

  /// Replaces the bookmark button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final log = context.readingLog;
    final progress = log.progressOf(article.id);
    final isRead = log.isRead(article.id);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return InkWell(
      onTap: () => context.push<void>(ArticlePage(articleId: article.id)),
      child: Container(
        padding: const EdgeInsets.only(top: Gap.lg, bottom: Gap.sm),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: context.colors.outlineVariant),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Kicker(article),
                      const SizedBox(height: 6),
                      Text(
                        article.headline,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleLarge?.copyWith(
                          fontSize: 18,
                          height: 1.25,
                          color: isRead
                              ? context.colors.onSurfaceVariant
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                if (context.prefs.showArtwork) ...[
                  const SizedBox(width: Gap.lg),
                  SizedBox(width: 96, height: 84, child: ArticleArt(article)),
                ],
              ],
            ),
            Row(
              children: [
                if (progress > 0 && !isRead) ...[
                  SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 2.5,
                      backgroundColor: context.colors.outlineVariant,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    reason ??
                        [
                          Fmt.ago(article.publishedAt),
                          '${article.readingMinutes} min',
                          if (isRead)
                            'Read'
                          else if (progress > 0)
                            '${(progress * 100).round()}% read',
                        ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ),
                trailing ?? BookmarkButton(article),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Large opening story.
class LeadStory extends StatelessWidget {
  const LeadStory(this.article, {super.key});

  final Article article;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(ArticlePage(articleId: article.id)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 200, child: ArticleArt(article)),
        const SizedBox(height: Gap.md),
        Kicker(article),
        const SizedBox(height: 6),
        Text(
          article.headline,
          style: context.text.headlineMedium?.copyWith(height: 1.18),
        ),
        const SizedBox(height: Gap.sm),
        Text(
          article.summary,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                'By ${article.author} · ${Fmt.ago(article.publishedAt)} · '
                '${article.readingMinutes} min',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            BookmarkButton(article),
          ],
        ),
        Divider(color: context.colors.onSurface),
      ],
    ),
  );
}

/// Section title set between newspaper rules.
class RuledHeader extends StatelessWidget {
  const RuledHeader(this.title, {super.key, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: Gap.xl),
    padding: const EdgeInsets.only(top: Gap.xs),
    decoration: BoxDecoration(
      border: Border(
        top: BorderSide(color: context.colors.onSurface, width: 2),
      ),
    ),
    child: SectionHeader(
      title,
      actionLabel: actionLabel,
      onAction: onAction,
      padding: const EdgeInsets.symmetric(vertical: 6),
    ),
  );
}
