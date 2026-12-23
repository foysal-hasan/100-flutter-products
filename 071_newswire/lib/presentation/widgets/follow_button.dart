import 'package:newswire/core/core.dart';

import '../../domain/follow.dart';
import '../reader_context.dart';

class FollowButton extends StatelessWidget {
  const FollowButton({super.key, required this.kind, required this.topic});

  final FollowKind kind;
  final String topic;

  @override
  Widget build(BuildContext context) {
    final isFollowing = context.interests.follows(kind, topic);
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(64, 40)),
      textStyle: WidgetStatePropertyAll(context.text.labelLarge),
    );
    void toggle() => context.toggleFollow(kind, topic);
    return isFollowing
        ? OutlinedButton(
            style: style,
            onPressed: toggle,
            child: const Text('Following'),
          )
        : FilledButton(
            style: style,
            onPressed: toggle,
            child: const Text('Follow'),
          );
  }
}
