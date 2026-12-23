import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/post.dart';
import '../cubits/posts_cubit.dart';
import '../pages/creator_page.dart';
import 'creator_tile.dart';

/// Loading and failure states of the post collection.
class PostsView extends StatelessWidget {
  const PostsView({super.key, required this.builder});

  final Widget Function(BuildContext context, List<Post> posts) builder;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PostsCubit>();
    final state = cubit.state;
    return switch (state.status) {
      LoadStatus.loading when state.items.isEmpty => const Center(
        child: CircularProgressIndicator(strokeWidth: 3),
      ),
      LoadStatus.failure when state.items.isEmpty => EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load',
        message: state.error,
        actionLabel: 'Try again',
        onAction: cubit.load,
      ),
      _ => builder(context, state.items),
    };
  }
}

/// Compact suggestion with a follow button.
class PersonCard extends StatelessWidget {
  const PersonCard(this.creator, {super.key});

  final Creator creator;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 150,
    child: AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(CreatorPage(id: creator.id)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Avatar(creator.name, size: 56),
          Column(
            children: [
              Text(
                creator.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
              Text(
                creator.followsMeSince == null
                    ? '${Fmt.compact(creator.followers)} followers'
                    : 'Follows you',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          FollowButton(creator),
        ],
      ),
    ),
  );
}
