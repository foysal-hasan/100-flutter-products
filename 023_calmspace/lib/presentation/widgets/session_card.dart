import 'package:calmspace/core/core.dart';

import '../../domain/meditation.dart';
import '../pages/session_page.dart';
import 'scene_art.dart';

/// Large picture card of a session, optionally with why it is suggested.
class SessionCard extends StatelessWidget {
  const SessionCard(this.session, {super.key, this.reason, this.height = 128});

  final Meditation session;
  final String? reason;
  final double height;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => context.push<void>(SessionPage(sessionId: session.id)),
    child: SizedBox(
      height: height,
      child: SceneArt(
        color: Color(session.color),
        seed: session.title.length,
        night: session.topic == Topic.sleep,
        radius: 28,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 10, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${session.minutes} min · ${session.guide}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  FavoriteButton(session, color: Colors.white),
                ],
              ),
              const Spacer(),
              Text(
                session.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.headlineSmall?.copyWith(
                  color: Colors.white,
                ),
              ),
              if (reason != null)
                Text(
                  reason!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(color: Colors.white),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class FavoriteButton extends StatelessWidget {
  const FavoriteButton(this.session, {super.key, this.color});

  final Meditation session;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: session.isFavorite ? 'Remove favorite' : 'Add favorite',
    color: color,
    onPressed: () => context.read<CollectionCubit<Meditation>>().update(
      session.copyWith(isFavorite: !session.isFavorite),
    ),
    icon: Icon(
      session.isFavorite
          ? Icons.favorite_rounded
          : Icons.favorite_border_rounded,
    ),
  );
}

/// Compact list row of a session.
class SessionRow extends StatelessWidget {
  const SessionRow(this.session, {super.key});

  final Meditation session;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: () => context.push<void>(SessionPage(sessionId: session.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 68,
            child: SceneArt(
              color: Color(session.color),
              seed: session.title.length,
              night: session.topic == Topic.sleep,
              radius: 18,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  '${session.minutes} min · ${session.guide}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          FavoriteButton(session, color: context.colors.primary),
        ],
      ),
    ),
  );
}
