import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../widgets/article_body.dart';
import '../widgets/article_widgets.dart';
import 'article_page.dart';

/// Swipeable digest of the day. Reaching a card counts it as briefed; the full
/// story is one tap away.
class BriefingPage extends StatefulWidget {
  const BriefingPage({super.key, required this.stories});

  /// Fixed when opened, so the deck does not reshuffle while reading.
  final List<Article> stories;

  @override
  State<BriefingPage> createState() => _BriefingPageState();
}

class _BriefingPageState extends State<BriefingPage> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() => _controller.nextPage(
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final count = widget.stories.length;
    final isDone = _index == count;
    return Scaffold(
      appBar: AppBar(
        title: Text(isDone ? 'Briefing' : 'Story ${_index + 1} of $count'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                spacing: 4,
                children: [
                  for (var i = 0; i < count; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 4,
                        color: i <= _index
                            ? context.colors.primary
                            : context.colors.outlineVariant,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  for (final story in widget.stories) _BriefingCard(story),
                  _Finished(widget.stories),
                ],
              ),
            ),
            if (!isDone)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(
                  spacing: Gap.md,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.push<void>(
                          ArticlePage(articleId: widget.stories[_index].id),
                        ),
                        child: const Text('Full story'),
                      ),
                    ),
                    Expanded(
                      child: FilledButton(
                        onPressed: _next,
                        child: Text(_index == count - 1 ? 'Finish' : 'Next'),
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

class _BriefingCard extends StatelessWidget {
  const _BriefingCard(this.article);

  final Article article;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
    children: [
      SizedBox(height: 210, child: ArticleArt(article)),
      const SizedBox(height: Gap.lg),
      Kicker(article),
      const SizedBox(height: Gap.sm),
      Text(
        article.headline,
        style: context.text.headlineMedium?.copyWith(height: 1.18),
      ),
      const SizedBox(height: Gap.md),
      Text(article.summary, style: context.text.bodyLarge),
      const SizedBox(height: Gap.lg),
      KeyPoints(article),
      const SizedBox(height: Gap.lg),
      Text(
        article.paragraphs.first,
        maxLines: 5,
        overflow: TextOverflow.ellipsis,
        style: context.text.bodyLarge?.copyWith(
          color: context.colors.onSurfaceVariant,
          height: 1.5,
        ),
      ),
    ],
  );
}

class _Finished extends StatelessWidget {
  const _Finished(this.stories);

  final List<Article> stories;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 32, 20, 12),
    children: [
      Icon(Icons.task_alt_rounded, size: 64, color: context.colors.primary),
      const SizedBox(height: Gap.lg),
      Text(
        'You are up to date',
        textAlign: TextAlign.center,
        style: context.text.headlineMedium,
      ),
      const SizedBox(height: Gap.xs),
      Text(
        'Go deeper into any of today\'s stories.',
        textAlign: TextAlign.center,
        style: context.text.bodyLarge?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: Gap.lg),
      for (final story in stories) ArticleRow(story),
      const SizedBox(height: Gap.xl),
      FilledButton(
        onPressed: () => context.pop<void>(),
        child: const Text('Back to the front page'),
      ),
    ],
  );
}
