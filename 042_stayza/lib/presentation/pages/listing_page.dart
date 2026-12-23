import 'package:stayza/core/core.dart';

import '../../domain/availability.dart';
import '../../domain/listing.dart';
import '../../domain/review.dart';
import '../cubits/preferences_cubit.dart';
import '../stay_context.dart';
import '../widgets/home_art.dart';
import '../widgets/listing_card.dart';
import '../widgets/neighbourhood_map.dart';
import '../widgets/review_tile.dart';
import 'calendar_page.dart';
import 'checkout_page.dart';
import 'reviews_page.dart';
import '../widgets/listing_sections.dart';

class ListingPage extends StatefulWidget {
  const ListingPage({super.key, required this.listingId});

  final String listingId;

  @override
  State<ListingPage> createState() => _ListingPageState();
}

class _ListingPageState extends State<ListingPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PreferencesCubit>().visited(widget.listingId);
    });
  }

  Future<void> _book(Listing home, DateSpan? suggestion) async {
    final dates = await context.push<DateSpan>(
      CalendarPage(listing: home, initial: suggestion),
    );
    if (dates != null && mounted) {
      await context.push<void>(CheckoutPage(listing: home, dates: dates));
    }
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watchListing(widget.listingId);
    if (home == null) return const Scaffold();
    final rating = context.watchRating(home.id);
    final opening = nextOpening(
      home,
      takenSpans(home, context.watch<BookingCubit>().items),
      now: DateTime.now(),
      nights: 3,
    );
    return Scaffold(
      bottomNavigationBar: _BookBar(
        home: home,
        opening: opening,
        onPressed: () => _book(home, opening),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 300,
            leading: const Padding(
              padding: EdgeInsets.all(6),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: BackButton(color: Color(0xFF14151A)),
              ),
            ),
            actions: [SaveButton(home), const SizedBox(width: 12)],
            flexibleSpace: FlexibleSpaceBar(background: HomeArt(home)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            sliver: SliverList.list(
              children: [
                Text(home.title, style: context.text.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  '${home.type} in ${home.place}',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                ListingFacts(home: home, rating: rating),
                const SizedBox(height: 20),
                PhotoStrip(home),
                const SectionHeader('About this place'),
                Text(
                  home.about,
                  style: context.text.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 20),
                HostRow(home),
                const SectionHeader('What it offers'),
                AmenityGrid(home.amenities),
                if (rating.count > 0) ...[
                  SectionHeader(
                    '${rating.label} from ${plural(rating.count, 'review')}',
                    actionLabel: 'See all',
                    onAction: () =>
                        context.push<void>(ReviewsPage(listing: home)),
                  ),
                  for (final r in filterReviews(rating.reviews).take(2))
                    ReviewTile(r),
                ],
                const SectionHeader('Where you will be'),
                NeighbourhoodMap(listing: home),
                const SizedBox(height: 12),
                Text(
                  home.neighbourhood,
                  style: context.text.bodyLarge?.copyWith(height: 1.5),
                ),
                const SectionHeader('Good to know'),
                HouseRule(
                  Icons.login_rounded,
                  'Check-in from ${home.checkInHour}:00, check-out by '
                  '${home.checkOutHour}:00',
                ),
                HouseRule(
                  Icons.nights_stay_outlined,
                  '${plural(home.minNights, 'night')} or more',
                ),
                HouseRule(
                  Icons.pets_rounded,
                  home.petsAllowed ? 'Pets are welcome' : 'No pets',
                ),
                HouseRule(
                  Icons.event_available_outlined,
                  '${home.policy.label} cancellation. ${home.policy.summary}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookBar extends StatelessWidget {
  const _BookBar({
    required this.home,
    required this.opening,
    required this.onPressed,
  });

  final Listing home;
  final DateSpan? opening;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.surface,
      border: Border(top: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${whole(home.nightly)} a night',
                    style: context.text.titleMedium,
                  ),
                  Text(
                    opening == null
                        ? 'Fully booked'
                        : 'Next free ${spanLabel(opening!)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: opening == null ? null : onPressed,
              child: const Text('Choose dates'),
            ),
          ],
        ),
      ),
    ),
  );
}
