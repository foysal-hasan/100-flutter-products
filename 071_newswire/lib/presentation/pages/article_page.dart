import 'package:flutter/services.dart';
import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/comment.dart';
import '../../domain/follow.dart';
import '../reader_context.dart';
import '../widgets/article_body.dart';
import '../widgets/article_widgets.dart';
import '../widgets/reading_list_sheets.dart';
import '../widgets/reading_sheets.dart';
import 'discussion_page.dart';
import 'topic_page.dart';

class ArticlePage extends StatefulWidget {
  const ArticlePage({super.key, required this.articleId});

  final String articleId;

  @override
  State<ArticlePage> createState() => _ArticlePageState();
}

class _ArticlePageState extends State<ArticlePage> {
  final _scroll = ScrollController();
  final _body = GlobalKey();
  final _progress = ValueNotifier<double>(0);
  double _recorded = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_track);
    WidgetsBinding.instance.addPostFrameCallback((_) => _track());
  }

  @override
  void dispose() {
    _scroll.dispose();
    _progress.dispose();
    super.dispose();
  }

  /// Progress is the share of the story that has passed the bottom edge.
  void _track() {
    final box = _body.currentContext?.findRenderObject() as RenderBox?;
    if (!mounted || box == null || !_scroll.hasClients) return;
    final seen = _scroll.offset + _scroll.position.viewportDimension;
    final value = (seen / box.size.height).clamp(0.0, 1.0);
    _progress.value = value;
    // Save in steps of 5% rather than on every frame.
    if (value >= _recorded + .05 || (value == 1 && _recorded < 1)) {
      _recorded = value;
      context.recordProgress(widget.articleId, value);
    }
  }

  Future<void> _share(Article article) async {
    await Clipboard.setData(
      ClipboardData(text: '${article.headline}\n${article.summary}'),
    );
    if (mounted) context.toast('Headline and summary copied');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Article>>();
    final article = cubit.byId(widget.articleId);
    if (article == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.article_outlined,
          title: 'Article unavailable',
        ),
      );
    }
    final related = edition(cubit.items)
        .where(
          (a) => a.id != article.id && a.topics.any(article.topics.contains),
        )
        .take(3);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Text size',
            onPressed: () => context.sheet<void>((_) => const TextStyleSheet()),
            icon: const Icon(Icons.format_size_rounded),
          ),
          IconButton(
            tooltip: 'Add to list',
            onPressed: () => context.sheet<void>(
              (_) => AddToListSheet(articleId: article.id),
            ),
            icon: const Icon(Icons.playlist_add_rounded),
          ),
          IconButton(
            tooltip: 'Copy to share',
            onPressed: () => _share(article),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          BookmarkButton(article),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (_, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 3,
              backgroundColor: context.colors.outlineVariant,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              key: _body,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [ArticleHeader(article), ArticleBody(article)],
            ),
            _Topics(article),
            const SizedBox(height: Gap.xl),
            _DiscussionLink(article),
            if (related.isNotEmpty) ...[
              const RuledHeader('Related stories'),
              for (final item in related) ArticleRow(item),
            ],
          ],
        ),
      ),
    );
  }
}

class _Topics extends StatelessWidget {
  const _Topics(this.article);

  final Article article;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Gap.sm,
    runSpacing: Gap.sm,
    children: [
      ActionChip(
        label: Text(article.category.label),
        onPressed: () => context.push<void>(
          TopicPage(kind: FollowKind.section, topic: article.category.name),
        ),
      ),
      for (final topic in article.topics)
        ActionChip(
          label: Text(topic),
          onPressed: () => context.push<void>(
            TopicPage(kind: FollowKind.topic, topic: topic),
          ),
        ),
    ],
  );
}

class _DiscussionLink extends StatelessWidget {
  const _DiscussionLink(this.article);

  final Article article;

  @override
  Widget build(BuildContext context) {
    final count = context
        .all<Comment>()
        .where((c) => c.articleId == article.id)
        .length;
    final isOpen = Comment.isOpen(article, DateTime.now());
    return AppCard(
      onTap: () => context.push<void>(DiscussionPage(articleId: article.id)),
      child: Row(
        children: [
          Icon(Icons.forum_outlined, color: context.colors.primary),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Discussion ($count)', style: context.text.titleMedium),
                Text(
                  isOpen
                      ? 'Share what you think with other readers'
                      : 'Closed three days after publication',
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
    );
  }
}
