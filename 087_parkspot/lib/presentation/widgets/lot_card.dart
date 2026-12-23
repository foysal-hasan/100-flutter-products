import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';
import '../../domain/pricing.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/lot_page.dart';
import 'city_plan.dart';
import 'common.dart';

/// Car park summary in the search results.
class LotCard extends StatelessWidget {
  const LotCard({super.key, required this.lot, required this.rating});

  final ParkingLot lot;
  final double? rating;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final isOpen = lot.isOpenAt(DateTime.now());
    final muted = context.colors.onSurfaceVariant;
    final metres = lot.distanceFrom(
      CityPlanPainter.user.dx,
      CityPlanPainter.user.dy,
    );
    final isTight = lot.freeCount / lot.bayCount < 0.18;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(LotPage(lotId: lot.id)),
      child: Row(
        children: [
          _FreeBadge(count: lot.freeCount, isTight: isTight, isOpen: isOpen),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        lot.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                    ),
                    if (prefs.savedLots.contains(lot.id)) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.bookmark_rounded,
                        size: 16,
                        color: context.colors.primary,
                      ),
                    ],
                  ],
                ),
                Text(
                  isOpen
                      ? '${prefs.distance(metres)} away, '
                            '${(metres / 80).ceil()} min walk'
                      : 'Closed now',
                  style: context.text.bodySmall?.copyWith(
                    color: isOpen ? muted : context.colors.error,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  spacing: 8,
                  children: [
                    if (rating != null)
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: Color(0xFFF5A524),
                          ),
                          Text(
                            rating!.toStringAsFixed(1),
                            style: context.text.labelMedium,
                          ),
                        ],
                      ),
                    if (lot.evBays.isNotEmpty)
                      Icon(Icons.bolt_rounded, size: 16, color: muted),
                    if (lot.accessibleBays.isNotEmpty)
                      Icon(Icons.accessible_rounded, size: 16, color: muted),
                    if (lot.amenities.contains(Amenity.covered))
                      Icon(Icons.roofing_rounded, size: 16, color: muted),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(money(lot.hourlyCents), style: context.text.titleLarge),
              Text(
                'per hour',
                style: context.text.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FreeBadge extends StatelessWidget {
  const _FreeBadge({
    required this.count,
    required this.isTight,
    required this.isOpen,
  });

  final int count;
  final bool isTight;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final tone = readable(
      context,
      !isOpen
          ? const Color(0xFF64748B)
          : isTight
          ? warnColor
          : freeColor,
    );
    return Container(
      width: 54,
      height: 58,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$count',
            style: context.text.titleLarge?.copyWith(color: tone, height: 1.1),
          ),
          Text('free', style: context.text.labelSmall?.copyWith(color: tone)),
        ],
      ),
    );
  }
}
