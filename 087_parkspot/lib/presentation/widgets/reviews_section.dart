import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';
import '../../domain/session.dart';

/// Rating summary, newest reviews and the driver's own review.
class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key, required this.lot});

  final ParkingLot lot;

  Future<void> _write(BuildContext context, Review? mine) =>
      context.sheet<void>((_) => _ReviewSheet(lot: lot, review: mine));

  @override
  Widget build(BuildContext context) {
    final userId = context.select((AccountCubit c) => c.state.user?.id);
    final reviews = [
      for (final r in context.watch<CollectionCubit<Review>>().items)
        if (r.lotId == lot.id) r,
    ]..sort((a, b) => b.at.compareTo(a.at));
    final mine = reviews
        .where((r) => r.id == 'by-$userId-${lot.id}')
        .firstOrNull;
    final hasParked = context
        .watch<CollectionCubit<ParkingSession>>()
        .items
        .any((s) => !s.isActive && s.lotId == lot.id);
    final average = averageRating(reviews);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          average == null
              ? 'Reviews'
              : '${average.toStringAsFixed(1)} from ${reviews.length} '
                    '${reviews.length == 1 ? 'review' : 'reviews'}',
          actionLabel: hasParked ? (mine == null ? 'Write' : 'Edit') : null,
          onAction: () => _write(context, mine),
        ),
        if (!hasParked)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'You can review ${lot.name} after your first visit.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        for (final review in reviews)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Avatar(review.author, size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              review.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleSmall,
                            ),
                          ),
                          RatingStars(review.rating.toDouble(), size: 15),
                        ],
                      ),
                      const SizedBox(height: 2),
                      if (review.text.isNotEmpty) Text(review.text),
                      Text(
                        Fmt.ago(review.at),
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.lot, required this.review});

  final ParkingLot lot;
  final Review? review;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  late final _text = TextEditingController(text: widget.review?.text);
  late int _rating = widget.review?.rating ?? 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final user = context.read<AccountCubit>().state.user!;
    final review = Review(
      id: 'by-${user.id}-${widget.lot.id}',
      lotId: widget.lot.id,
      author: user.name,
      rating: _rating,
      text: _text.text.trim(),
      at: DateTime.now(),
    );
    final cubit = context.read<CollectionCubit<Review>>();
    widget.review == null ? cubit.add(review) : cubit.update(review);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      Text('How was ${widget.lot.name}?', style: context.text.titleLarge),
      Center(
        child: RatingStars(
          _rating.toDouble(),
          size: 44,
          onChanged: (value) => setState(() => _rating = value),
        ),
      ),
      TextField(
        controller: _text,
        maxLines: 3,
        maxLength: 200,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Bays, lighting, queues at the exit',
        ),
      ),
      FilledButton(
        onPressed: _rating == 0 ? null : _save,
        child: const Text('Post review'),
      ),
    ],
  );
}
