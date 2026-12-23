import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import 'common.dart';

/// Group colour with a large faded symbol. Dark enough for white text in every
/// colour a group can have.
class GroupBanner extends StatelessWidget {
  const GroupBanner({super.key, required this.group, required this.child});

  final Group group;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = Color(group.color);
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(color, Colors.black, 0.14)!,
              Color.lerp(color, Colors.black, 0.38)!,
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -18,
              top: -26,
              child: Transform.rotate(
                angle: -0.22,
                child: Icon(
                  group.kind.icon,
                  size: 136,
                  color: Colors.white.withValues(alpha: 0.13),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}
