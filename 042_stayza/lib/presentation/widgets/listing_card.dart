import 'package:stayza/core/core.dart';

import '../../domain/listing.dart';
import '../../domain/pricing.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/listing_page.dart';
import '../stay_context.dart';
import 'home_art.dart';
import 'save_sheet.dart';

/// Heart on top of artwork: saves to a wishlist, or removes from all.
class SaveButton extends StatelessWidget {
  const SaveButton(this.listing, {super.key});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final saved = context.watchSaved(listing.id);
    return IconButton.filled(
      tooltip: saved ? 'Remove from wishlists' : 'Save to wishlist',
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFFE11D48),
      ),
      onPressed: () => saved
          ? context.unsave(listing)
          : context.sheet<void>((_) => SaveSheet(listing)),
      icon: Icon(
        saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      ),
    );
  }
}

class RatingLabel extends StatelessWidget {
  const RatingLabel(this.listingId, {super.key});

  final String listingId;

  @override
  Widget build(BuildContext context) {
    final rating = context.watchRating(listingId);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        const Icon(Icons.star_rounded, size: 18),
        Text(rating.label, style: context.text.labelLarge),
      ],
    );
  }
}

class ListingCard extends StatelessWidget {
  const ListingCard(this.listing, {super.key, this.dates});

  final Listing listing;

  /// Dates of the search, used for the stay total.
  final DateSpan? dates;

  @override
  Widget build(BuildContext context) {
    final isFavourite = context.watchRating(listing.id).isFavourite;
    final showTotal = context.select((PreferencesCubit c) => c.state.showTotal);
    final nights = dates?.nights ?? listing.minNights;
    final price = showTotal
        ? '${whole(StayQuote(listing: listing, nights: nights).total)} for '
              '${plural(nights, 'night')}, fees included'
        : '${whole(listing.nightly)} per night';
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => context.push<void>(ListingPage(listingId: listing.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 230,
              width: double.infinity,
              child: HomeArt(
                listing,
                radius: 22,
                child: Stack(
                  children: [
                    if (isFavourite)
                      const Positioned(top: 16, left: 14, child: _Badge()),
                    Positioned(top: 8, right: 8, child: SaveButton(listing)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    listing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                RatingLabel(listing.id),
              ],
            ),
            Text(
              '${listing.place}, sleeps ${listing.guests}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(price, style: context.text.titleSmall),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      'Guest favourite',
      style: context.text.labelMedium?.copyWith(
        color: const Color(0xFF14151A),
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// Compact row with thumbnail, used where the home is context.
class ListingRow extends StatelessWidget {
  const ListingRow(this.listing, {super.key, this.onTap, this.trailing});

  final Listing listing;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(10),
    onTap:
        onTap ?? () => context.push<void>(ListingPage(listingId: listing.id)),
    child: Row(
      children: [
        SizedBox(width: 92, height: 72, child: HomeArt(listing, radius: 12)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                listing.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
              Text(
                listing.place,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        trailing ?? const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}
