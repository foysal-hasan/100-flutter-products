import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../pages/creator_page.dart';
import 'lookups.dart';

class FollowButton extends StatelessWidget {
  const FollowButton(this.creator, {super.key, this.isLarge = false});

  final Creator creator;
  final bool isLarge;

  Future<void> _tap(BuildContext context) async {
    final cubit = context.read<CreatorsCubit>();
    if (creator.isFollowed && creator.isPrivate) {
      final confirmed = await context.confirm(
        title: 'Unfollow ${creator.name}?',
        message: 'This account is private. You need approval to follow again.',
        action: 'Unfollow',
      );
      if (!confirmed) return;
    }
    await cubit.update(creator.toggleFollow());
  }

  @override
  Widget build(BuildContext context) {
    final size = Size(isLarge ? 64 : 92, isLarge ? 48 : 38);
    final label = switch (creator.follow) {
      FollowState.none =>
        creator.followsMeSince == null ? 'Follow' : 'Follow back',
      FollowState.requested => 'Requested',
      FollowState.following => 'Following',
    };
    const padding = EdgeInsets.symmetric(horizontal: 14);
    return creator.follow == FollowState.none
        ? FilledButton(
            style: FilledButton.styleFrom(minimumSize: size, padding: padding),
            onPressed: () => _tap(context),
            child: Text(label),
          )
        : OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: size,
              padding: padding,
            ),
            onPressed: () => _tap(context),
            child: Text(label),
          );
  }
}

class CreatorTile extends StatelessWidget {
  const CreatorTile(this.creator, {super.key, this.subtitle, this.trailing});

  final Creator creator;
  final String? subtitle;

  /// Defaults to a follow button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    leading: Avatar(context.nameOf(creator.id), size: 48),
    title: Row(
      spacing: 4,
      children: [
        Flexible(
          child: Text(
            context.nameOf(creator.id),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
        ),
        if (creator.isPrivate)
          const Icon(
            Icons.lock_outline_rounded,
            semanticLabel: 'Private account',
            size: 14,
          ),
      ],
    ),
    subtitle: Text(
      subtitle ?? '@${creator.handle}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: trailing ?? (creator.id == me ? null : FollowButton(creator)),
    onTap: creator.id == me
        ? null
        : () => context.push<void>(CreatorPage(id: creator.id)),
  );
}
