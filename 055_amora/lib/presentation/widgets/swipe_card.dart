import 'package:amora/core/core.dart';

import '../../domain/compatibility.dart';
import '../../domain/profile.dart';
import 'lookups.dart';
import 'portrait_view.dart';
import 'score_badge.dart';

/// Draggable card that reports a decision past a threshold.
class SwipeCard extends StatefulWidget {
  const SwipeCard({
    super.key,
    required this.child,
    required this.onLike,
    required this.onPass,
  });

  final Widget child;
  final VoidCallback onLike;
  final VoidCallback onPass;

  @override
  State<SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<SwipeCard> {
  static const _threshold = 110.0;
  double _dx = 0;
  bool _isDragging = false;

  void _release(DragEndDetails _) {
    final dx = _dx;
    setState(() {
      _dx = 0;
      _isDragging = false;
    });
    if (dx > _threshold) widget.onLike();
    if (dx < -_threshold) widget.onPass();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onHorizontalDragUpdate: (d) => setState(() {
      _dx += d.delta.dx;
      _isDragging = true;
    }),
    onHorizontalDragEnd: _release,
    child: AnimatedContainer(
      duration: Duration(milliseconds: _isDragging ? 0 : 220),
      curve: Curves.easeOutCubic,
      transform: Matrix4.translationValues(_dx, 0, 0)..rotateZ(_dx / 1600),
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_dx.abs() > 30)
            Align(
              alignment: Alignment(_dx > 0 ? -0.75 : 0.75, -0.85),
              child: CircleAvatar(
                radius: 34,
                backgroundColor: context.colors.surfaceContainerLowest,
                child: Icon(
                  _dx > 0 ? Icons.favorite_rounded : Icons.close_rounded,
                  size: 34,
                  color: _dx > 0
                      ? context.colors.primary
                      : context.colors.onSurface,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class ProfileCard extends StatelessWidget {
  const ProfileCard(this.profile, {super.key, required this.onTap});

  final Profile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final match = compatibility(context.watchMe(), profile);
    final prompt = profile.prompts.firstOrNull;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: ColoredBox(
            color: context.colors.surfaceContainerLowest,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      PortraitView(
                        profile.portrait,
                        label: 'Portrait of ${profile.firstName}',
                      ),
                      if (match != null)
                        Positioned(
                          right: 14,
                          top: 14,
                          child: ScoreBadge(match, size: 50),
                        ),
                      if (profile.likesYou)
                        const Positioned(
                          left: 16,
                          top: 18,
                          child: _LikesYouTag(),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NameLine(profile),
                      const SizedBox(height: 2),
                      Text(
                        '${profile.job}  ·  ${context.distanceOf(profile)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      if (prompt != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          prompt.question,
                          style: context.text.labelMedium?.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          prompt.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyLarge,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NameLine extends StatelessWidget {
  const NameLine(this.profile, {super.key, this.style});

  final Profile profile;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Flexible(
        child: Text(
          '${profile.firstName}, ${profile.age}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style ?? context.text.headlineSmall,
        ),
      ),
      if (profile.isVerified)
        Icon(
          Icons.verified_rounded,
          semanticLabel: 'Verified',
          size: 20,
          color: context.colors.tertiary,
        ),
    ],
  );
}

class _LikesYouTag extends StatelessWidget {
  const _LikesYouTag();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: context.colors.primary,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      'Likes you',
      style: context.text.labelMedium?.copyWith(
        color: context.colors.onPrimary,
      ),
    ),
  );
}
