import 'package:showtime/core/core.dart';

import '../widgets/office_view.dart';
import '../widgets/review_tile.dart';
import 'review_form_page.dart';

/// All reviews of a film with a star breakdown.
class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key, required this.movieId});

  final String movieId;

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  int? _stars;

  @override
  Widget build(BuildContext context) {
    final office = context.watchOffice();
    final movie = office.movie(widget.movieId);
    if (movie == null) return Scaffold(appBar: AppBar());
    final all = office.reviewsOf(movie.id);
    final shown = all
        .where((r) => _stars == null || r.stars == _stars)
        .toList();
    final canReview = office.canReview(movie.id, DateTime.now());
    final hasMine = office.myReview(movie.id) != null;
    return Scaffold(
      appBar: AppBar(title: Text(movie.title)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: canReview
              ? FilledButton(
                  onPressed: () =>
                      context.push<void>(ReviewFormPage(movieId: movie.id)),
                  child: Text(hasMine ? 'Edit your review' : 'Write a review'),
                )
              : Text(
                  'Reviews open once you have seen the film with us.',
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            children: [
              Text(
                office.ratingOf(movie).toStringAsFixed(1),
                style: context.text.displayMedium,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  spacing: 5,
                  children: [
                    for (var stars = 5; stars >= 1; stars--)
                      Row(
                        children: [
                          SizedBox(
                            width: 16,
                            child: Text(
                              '$stars',
                              style: context.text.labelSmall,
                            ),
                          ),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: all.isEmpty
                                  ? 0
                                  : all.where((r) => r.stars == stars).length /
                                        all.length,
                              minHeight: 7,
                              borderRadius: BorderRadius.circular(7),
                              color: context.amber,
                              backgroundColor: context.colors.outlineVariant,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ChoiceChips<int?>(
            values: const [null, 5, 4, 3, 2, 1],
            selected: _stars,
            labelOf: (s) => s == null
                ? 'All'
                : s == 1
                ? '1 star'
                : '$s stars',
            onSelected: (s) => setState(() => _stars = s),
          ),
          const SizedBox(height: 18),
          if (shown.isEmpty)
            EmptyState(
              icon: Icons.rate_review_outlined,
              title: 'No reviews here',
              actionLabel: _stars == null ? null : 'Clear filters',
              onAction: () => setState(() => _stars = null),
            ),
          for (final review in shown) ReviewTile(review: review),
        ],
      ),
    );
  }
}
