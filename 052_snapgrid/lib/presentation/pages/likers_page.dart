import 'package:snapgrid/core/core.dart';

import '../cubits/posts_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/creator_tile.dart';
import '../widgets/lookups.dart';

/// Named people who liked one of the user's posts.
class LikersPage extends StatelessWidget {
  const LikersPage({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context) {
    final post = context.select((PostsCubit c) => c.byId(postId));
    final creators = context.watch<CreatorsCubit>();
    final safety = context.watch<SafetyCubit>();
    final likes =
        post?.recentLikes.where((l) => !safety.isBlocked(l.by)).toList() ?? [];
    return Scaffold(
      appBar: AppBar(title: Text('${Fmt.number(post?.likeCount ?? 0)} likes')),
      body: ListView(
        children: [
          for (final like in likes)
            if (creators.byId(like.by) case final creator?)
              CreatorTile(
                creator,
                subtitle: '@${creator.handle}  ·  ${Fmt.ago(like.at)}',
              ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Only recent likes are listed by name.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
