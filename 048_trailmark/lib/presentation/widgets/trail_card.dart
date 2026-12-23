import 'package:trailmark/core/core.dart';

import '../../domain/community.dart';
import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';
import '../pages/trail_page.dart';
import 'landscape.dart';
import 'list_sheet.dart';

Color difficultyColor(Difficulty d) => switch (d) {
  Difficulty.easy => const Color(0xFF16A34A),
  Difficulty.moderate => const Color(0xFFD97706),
  Difficulty.hard => const Color(0xFFDC2626),
};

String hours(int minutes) => minutes < 60
    ? '$minutes min'
    : minutes % 60 == 0
    ? '${minutes ~/ 60}h'
    : '${minutes ~/ 60}h ${minutes % 60}m';

double trailRating(BuildContext context, String trailId) => averageStars(
  context.watch<CollectionCubit<Review>>().items.where(
    (r) => r.trailId == trailId,
  ),
);

/// Heart that reflects any list; opens the list picker.
class SaveButton extends StatelessWidget {
  const SaveButton(this.trail, {super.key, this.onArtwork = false});

  final Trail trail;

  /// Adds a light disc for use on top of scenery.
  final bool onArtwork;

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<CollectionCubit<TrailList>>().items.any(
      (l) => l.trailIds.contains(trail.id),
    );
    return IconButton(
      tooltip: 'Save ${trail.name} to a list',
      style: onArtwork
          ? IconButton.styleFrom(
              backgroundColor: context.colors.surfaceContainerLowest,
            )
          : null,
      onPressed: () => context.sheet<void>((_) => ListSheet(trail: trail)),
      icon: Icon(
        saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        color: context.colors.tertiary,
      ),
    );
  }
}

/// Trail summary topped by scenery built from its elevation.
class TrailCard extends StatelessWidget {
  const TrailCard(this.trail, {super.key});

  final Trail trail;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final report = currentCondition(
      context.watch<CollectionCubit<ConditionReport>>().items,
      trail.id,
      DateTime.now(),
    );
    final rating = trailRating(context, trail.id);
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(TrailPage(trailId: trail.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 138,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Landscape(trail),
                Positioned(
                  top: 8,
                  right: 8,
                  child: SaveButton(trail, onArtwork: true),
                ),
                if (report != null && report.status != TrailStatus.clear)
                  Positioned(
                    left: 12,
                    top: 14,
                    child: ConditionTag(report.status),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        trail.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleLarge,
                      ),
                    ),
                    if (rating > 0) ...[
                      const Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: Color(0xFFF5A524),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        rating.toStringAsFixed(1),
                        style: context.text.titleSmall,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${trail.region}, ${settings.distance(trail.km)}, '
                  '${hours(trail.estimate(settings.pace).inMinutes)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  spacing: 6,
                  children: [
                    Pill(
                      trail.difficulty.label,
                      color: difficultyColor(trail.difficulty),
                    ),
                    Pill(
                      settings.height(trail.gain),
                      icon: Icons.trending_up_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ConditionTag extends StatelessWidget {
  const ConditionTag(this.status, {super.key});

  final TrailStatus status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: status.color,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        Icon(status.icon, size: 14, color: Colors.white),
        Text(
          status.label,
          style: context.text.labelMedium?.copyWith(color: Colors.white),
        ),
      ],
    ),
  );
}

/// Compact trail row for lists and pickers.
class TrailRow extends StatelessWidget {
  const TrailRow(this.trail, {super.key, this.trailing, this.onTap});

  final Trail trail;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap ?? () => context.push<void>(TrailPage(trailId: trail.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 76,
              height: 60,
              child: Landscape(trail, radius: 14),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trail.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${trail.difficulty.label}, ${settings.distance(trail.km)}, '
                    '${settings.height(trail.gain)} up',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
