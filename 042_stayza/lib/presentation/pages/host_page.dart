import 'package:stayza/core/core.dart';

import '../../domain/review.dart';
import '../stay_context.dart';
import '../widgets/listing_card.dart';
import '../widgets/review_tile.dart';

class HostPage extends StatelessWidget {
  const HostPage({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final homes = context
        .watch<ListingCubit>()
        .items
        .where((l) => l.host == name)
        .toList();
    final ids = {for (final h in homes) h.id};
    final rating = RatingSummary(
      context
          .watch<ReviewCubit>()
          .items
          .where((r) => ids.contains(r.listingId))
          .toList(),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Your host')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Avatar(name, size: 84),
                const SizedBox(height: 12),
                Text(name, style: context.text.headlineSmall),
                if (rating.isFavourite)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Pill(
                      'Loved by guests',
                      icon: Icons.favorite_rounded,
                    ),
                  ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    for (final (value, label) in [
                      (rating.label, 'Rating'),
                      ('${rating.count}', 'Reviews'),
                      ('${homes.length}', homes.length == 1 ? 'Home' : 'Homes'),
                    ])
                      Expanded(
                        child: Column(
                          children: [
                            Text(value, style: context.text.titleLarge),
                            Text(label, style: context.text.bodySmall),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          SectionHeader('${name.split(' ').first} hosts'),
          for (final home in homes)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ListingRow(home),
            ),
          const SectionHeader('What guests say'),
          for (final r in filterReviews(rating.reviews)) ReviewTile(r),
        ],
      ),
    );
  }
}
