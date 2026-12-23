import 'package:volunteerly/core/core.dart';

import '../../domain/commitment.dart';
import '../../domain/impact.dart';

class BadgesPage extends StatelessWidget {
  const BadgesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Badges')),
    body: CollectionView<Commitment>(
      builder: (context, items) => GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisExtent: 206,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: impactBadges.length,
        itemBuilder: (_, i) => _BadgeTile(badge: impactBadges[i], items: items),
      ),
    ),
  );
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge, required this.items});

  final ImpactBadge badge;
  final List<Commitment> items;

  @override
  Widget build(BuildContext context) {
    final isEarned = badge.isEarned(items);
    return AppCard(
      color: isEarned ? context.colors.tertiary.withValues(alpha: 0.14) : null,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isEarned)
            CircleAvatar(
              radius: 42,
              backgroundColor: context.colors.tertiary,
              child: Icon(badge.icon, size: 40, color: const Color(0xFF3B2300)),
            )
          else
            ProgressRing(
              value: badge.progress(items),
              size: 84,
              thickness: 7,
              child: Icon(
                badge.icon,
                size: 34,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: Gap.md),
          Text(
            badge.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleMedium,
          ),
          Text(
            badge.goal,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall,
          ),
          Text(
            isEarned
                ? 'Earned'
                : '${hoursText(badge.value(items))} of ${badge.target.round()}',
            style: context.text.labelMedium?.copyWith(
              color: isEarned
                  ? context.colors.onSurface
                  : context.colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
