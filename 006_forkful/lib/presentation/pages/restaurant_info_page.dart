import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/restaurant.dart';
import '../../domain/review.dart';
import '../formatting.dart';
import '../widgets/option_row.dart';
import '../widgets/review_card.dart';

enum _ReviewSort { newest, highest, lowest }

class RestaurantInfoPage extends StatefulWidget {
  const RestaurantInfoPage({super.key, required this.id});

  final String id;

  @override
  State<RestaurantInfoPage> createState() => _RestaurantInfoPageState();
}

class _RestaurantInfoPageState extends State<RestaurantInfoPage> {
  _ReviewSort _sort = _ReviewSort.newest;

  @override
  Widget build(BuildContext context) {
    final r = context.select(
      (CollectionCubit<Restaurant> c) => c.byId(widget.id),
    );
    if (r == null) return Scaffold(appBar: AppBar());
    return Scaffold(
      appBar: AppBar(title: Text(r.name)),
      body: CollectionView<Review>(
        builder: (context, all) {
          final reviews = all.where((v) => v.restaurantId == r.id).toList()
            ..sort(
              (a, b) => switch (_sort) {
                _ReviewSort.newest => b.createdAt.compareTo(a.createdAt),
                _ReviewSort.highest => b.stars.compareTo(a.stars),
                _ReviewSort.lowest => a.stars.compareTo(b.stars),
              },
            );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              Text(r.about, style: context.text.bodyLarge),
              const SizedBox(height: Gap.lg),
              OptionGroupCard(
                children: [
                  OptionRow(
                    icon: Icons.schedule_rounded,
                    title:
                        '${hoursLabel(r.opensAt)} to ${hoursLabel(r.closesAt)}, every day',
                    subtitle: r.isOpenAt(Clock.now())
                        ? 'Open now'
                        : opensLabel(r),
                  ),
                  OptionRow(
                    icon: Icons.place_outlined,
                    title: r.street,
                    subtitle: '${r.distanceKm} km away',
                  ),
                ],
              ),
              const SectionHeader('Reviews'),
              if (reviews.isEmpty)
                const EmptyState(
                  icon: Icons.rate_review_outlined,
                  title: 'No written reviews yet',
                  message: 'Order from here and be the first.',
                )
              else ...[
                RatingSummary(restaurant: r, reviews: reviews),
                const SizedBox(height: Gap.lg),
                ChoiceChips<_ReviewSort>(
                  values: _ReviewSort.values,
                  selected: _sort,
                  labelOf: (s) => switch (s) {
                    _ReviewSort.newest => 'Newest',
                    _ReviewSort.highest => 'Highest',
                    _ReviewSort.lowest => 'Lowest',
                  },
                  onSelected: (s) => setState(() => _sort = s),
                ),
                const SizedBox(height: Gap.md),
                for (final review in reviews)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.md),
                    child: ReviewCard(review),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
