import 'package:campnest/core/core.dart';

import '../../domain/site.dart';
import '../../domain/stay.dart';
import '../camp_desk.dart';
import '../pages/site_page.dart';
import 'camp_scene.dart';

class HeartButton extends StatelessWidget {
  const HeartButton(this.site, {super.key});

  final Campsite site;

  @override
  Widget build(BuildContext context) {
    final saved =
        context.watch<CollectionCubit<SavedSite>>().byId(site.id) != null;
    return IconButton(
      tooltip: saved ? 'Unsave ${site.name}' : 'Save ${site.name}',
      style: IconButton.styleFrom(
        backgroundColor: context.colors.surfaceContainerLowest,
      ),
      onPressed: () => context.toggleSaved(site),
      icon: Icon(
        saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: saved ? const Color(0xFFDC2626) : context.colors.onSurface,
      ),
    );
  }
}

class RatingLabel extends StatelessWidget {
  const RatingLabel(this.siteId, {super.key});

  final String siteId;

  @override
  Widget build(BuildContext context) {
    final rating = context.watchRating(siteId);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        const Icon(Icons.star_rounded, size: 18, color: Color(0xFFF5A524)),
        Text(
          rating == 0 ? 'New' : rating.toStringAsFixed(1),
          style: context.text.titleSmall,
        ),
      ],
    );
  }
}

/// Large site card. With [dates] it shows how many plots are free.
class SiteCard extends StatelessWidget {
  const SiteCard(this.site, {super.key, this.dates});

  final Campsite site;
  final StayDates? dates;

  @override
  Widget build(BuildContext context) {
    final stay = dates;
    final free = stay == null
        ? null
        : Plot.count -
              takenPlots(context.watchOccupied(), site.id, stay).length;
    final closed = !site.isOpen(stay?.start ?? DateTime.now());
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(SitePage(siteId: site.id, dates: stay)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 164,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CampScene(region: site.region, seed: site.id.hashCode % 97),
                Positioned(top: 8, right: 8, child: HeartButton(site)),
                if (closed || (free != null && free <= 5))
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: _Tag(
                      closed
                          ? 'Opens in ${monthName(site.openMonth)}'
                          : 'Only $free plots left',
                    ),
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
                        site.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleLarge,
                      ),
                    ),
                    RatingLabel(site.id),
                  ],
                ),
                Text(
                  site.region,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        children: [
                          for (final a in site.amenities.take(6))
                            Tooltip(
                              message: a.label,
                              child: Icon(
                                a.icon,
                                size: 20,
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      cents(site.priceCents),
                      style: context.text.titleLarge?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                    Text(
                      ' a night',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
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

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xE6211A10),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      style: context.text.labelMedium?.copyWith(color: Colors.white),
    ),
  );
}
