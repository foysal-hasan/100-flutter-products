import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../pages/want_page.dart';
import 'cover_art.dart';

/// Wanted record with its limit and the number of copies that fit.
class WantTile extends StatelessWidget {
  const WantTile({super.key, required this.crate, required this.want});

  final Crate crate;
  final Want want;

  @override
  Widget build(BuildContext context) {
    final matches = crate.matchesFor(want);
    final listings = crate.listingsFor(want);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        onTap: () => context.push<void>(WantPage(id: want.id)),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 78,
              child: CoverArt(
                title: want.title,
                artist: want.artist,
                color: want.color,
                year: want.year,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    want.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    want.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    matches.isNotEmpty
                        ? 'From ${context.money(matches.first.totalCents)}, '
                              'within your limit'
                        : listings.isEmpty
                        ? 'No copies for sale'
                        : '${listings.length} for sale, none that fit',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: matches.isNotEmpty
                          ? context.positive
                          : context.colors.onSurfaceVariant,
                      fontWeight: matches.isNotEmpty ? FontWeight.w600 : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (want.isPriority)
                  Icon(
                    Icons.priority_high_rounded,
                    size: 20,
                    color: context.colors.primary,
                  ),
                Text(
                  context.money(want.maxCents, short: true),
                  style: context.text.titleMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
