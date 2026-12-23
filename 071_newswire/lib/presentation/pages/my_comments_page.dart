import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/comment.dart';
import '../reader_context.dart';
import 'discussion_page.dart';

class MyCommentsPage extends StatelessWidget {
  const MyCommentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AccountCubit>().state.user?.id;
    final all = context.all<Comment>();
    final mine = all.where((c) => c.isBy(userId)).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    final headlines = {
      for (final a in context.all<Article>()) a.id: a.headline,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('My comments')),
      body: mine.isEmpty
          ? const EmptyState(
              icon: Icons.forum_outlined,
              title: 'You have not commented yet',
              message: 'Open a story and join its discussion.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              itemCount: mine.length,
              separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
              itemBuilder: (context, i) {
                final comment = mine[i];
                final replies = all
                    .where((c) => c.parentId == comment.id)
                    .length;
                return AppCard(
                  onTap: () => context.push<void>(
                    DiscussionPage(articleId: comment.articleId),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        headlines[comment.articleId] ?? 'Removed story',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: Gap.sm),
                      Text(comment.body, style: context.text.bodyLarge),
                      const SizedBox(height: Gap.sm),
                      Text(
                        '${comment.likes} likes · '
                        '$replies ${replies == 1 ? 'reply' : 'replies'} · '
                        '${Fmt.ago(comment.at)}',
                        style: context.text.labelMedium,
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
