import 'package:clinicly/core/core.dart';

import '../../domain/doctor.dart';
import '../widgets/care_context.dart';
import '../widgets/review_tile.dart';

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key, required this.doctorId});

  final String doctorId;

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  /// Shown star count, or null for all.
  int? _stars;

  @override
  Widget build(BuildContext context) {
    final doctor = context.doctor(widget.doctorId);
    if (doctor == null) return const Scaffold();
    final all =
        context.reviews.where((r) => r.doctorId == widget.doctorId).toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    final shown = all
        .where((r) => _stars == null || r.rating == _stars)
        .toList();
    final rating = ratingOf(doctor, all);
    return Scaffold(
      appBar: AppBar(title: Text(doctor.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Row(
            children: [
              Text(
                rating.rating.toStringAsFixed(1),
                style: context.text.displayMedium,
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingStars(rating.rating, size: 22),
                  Text('${rating.count} ratings, ${all.length} written'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ChoiceChips<int?>(
            values: const [null, 5, 4, 3, 2, 1],
            selected: _stars,
            labelOf: (n) => n == null ? 'All' : '$n stars',
            onSelected: (n) => setState(() => _stars = n),
          ),
          const SizedBox(height: 14),
          if (shown.isEmpty)
            const EmptyState(
              icon: Icons.reviews_outlined,
              title: 'No reviews here',
              message: 'Nobody gave this rating yet.',
            ),
          for (final review in shown) ReviewTile(review: review),
        ],
      ),
    );
  }
}
