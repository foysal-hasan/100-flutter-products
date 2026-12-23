import 'package:forumly/core/core.dart';

import '../../domain/forum.dart';
import '../forum_actions.dart';

/// Rounded square with the icon of a community.
class CommunityBadge extends StatelessWidget {
  const CommunityBadge(this.community, {super.key, this.size = 44});

  final Community community;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: community.color,
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: Icon(community.icon.icon, size: size * 0.54, color: Colors.white),
  );
}

class JoinButton extends StatelessWidget {
  const JoinButton(this.community, {super.key});

  final Community community;

  @override
  Widget build(BuildContext context) {
    const size = Size(76, 38);
    void toggle() => context.toggleJoined(community);
    return community.joined
        ? OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: size,
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            onPressed: toggle,
            child: const Text('Joined'),
          )
        : FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: size,
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            onPressed: toggle,
            child: const Text('Join'),
          );
  }
}
