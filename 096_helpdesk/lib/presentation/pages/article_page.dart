import 'package:flutter/services.dart';
import 'package:helpdesk/core/core.dart';

import '../../domain/library.dart';
import '../../domain/people.dart';
import '../desk.dart';
import 'article_form_page.dart';
import '../widgets/tone.dart';

class ArticlePage extends StatefulWidget {
  const ArticlePage({super.key, required this.id});

  final String id;

  @override
  State<ArticlePage> createState() => _ArticlePageState();
}

class _ArticlePageState extends State<ArticlePage> {
  bool? _vote;

  void _rate(Article a, {required bool helpful}) {
    if (_vote == helpful) return;
    final undo = _vote != null;
    context.read<CollectionCubit<Article>>().update(
      helpful
          ? a.copyWith(
              helpful: a.helpful + 1,
              unhelpful: a.unhelpful - (undo ? 1 : 0),
            )
          : a.copyWith(
              unhelpful: a.unhelpful + 1,
              helpful: a.helpful - (undo ? 1 : 0),
            ),
    );
    setState(() => _vote = helpful);
  }

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final cubit = context.watch<CollectionCubit<Article>>();
    final article = cubit.byId(widget.id);
    if (article == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.menu_book_outlined,
          title: 'Article not found',
        ),
      );
    }
    final canPublish = desk.can(Permission.publishArticles);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Copy text',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: article.body));
              if (context.mounted) context.toast('Article text copied');
            },
            icon: const Icon(Icons.copy_rounded),
          ),
          if (canPublish || article.authorId == meId)
            IconButton(
              tooltip: 'Edit article',
              onPressed: () =>
                  context.push<void>(ArticleFormPage(article: article)),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Row(
            spacing: Gap.sm,
            children: [
              Pill(article.topic.label, icon: article.topic.icon),
              if (!article.published)
                Pill('Draft', color: context.tone(const Color(0xFF64748B)))
              else if (article.needsReview(DateTime.now()))
                Pill(
                  'Needs review',
                  color: context.tone(const Color(0xFFB45309)),
                ),
            ],
          ),
          const SizedBox(height: Gap.md),
          Text(article.title, style: context.text.headlineSmall),
          const SizedBox(height: Gap.sm),
          Text(
            '${desk.agentName(article.authorId)} · updated '
            '${Fmt.date(article.updatedAt)}',
            style: muted,
          ),
          const Divider(height: 40),
          SelectableText(
            article.body,
            style: context.text.bodyLarge?.copyWith(height: 1.6),
          ),
          const SizedBox(height: Gap.xxl),
          if (!article.published)
            canPublish
                ? FilledButton(
                    onPressed: () {
                      cubit.update(
                        article.copyWith(
                          published: true,
                          updatedAt: DateTime.now(),
                        ),
                      );
                      context.toast('Article published');
                    },
                    child: const Text('Publish'),
                  )
                : Text(
                    'A team lead publishes this draft after review.',
                    style: muted,
                  )
          else
            AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Did this help?', style: context.text.titleSmall),
                        Text(
                          article.helpfulness == null
                              ? 'No votes yet'
                              : '${Fmt.percent(article.helpfulness!)} of '
                                    '${article.votes} readers said yes',
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Helpful',
                    isSelected: _vote == true,
                    onPressed: () => _rate(article, helpful: true),
                    icon: const Icon(Icons.thumb_up_outlined),
                    selectedIcon: const Icon(Icons.thumb_up_rounded),
                  ),
                  IconButton(
                    tooltip: 'Not helpful',
                    isSelected: _vote == false,
                    onPressed: () => _rate(article, helpful: false),
                    icon: const Icon(Icons.thumb_down_outlined),
                    selectedIcon: const Icon(Icons.thumb_down_rounded),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
