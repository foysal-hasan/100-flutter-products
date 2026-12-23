import 'package:meetcircle/core/core.dart';

import '../../domain/meetup.dart';
import '../../domain/member.dart';
import '../cubits/events_cubit.dart';
import '../safety/safety_cubit.dart';
import 'lookups.dart';

class ReviewList extends StatelessWidget {
  const ReviewList(this.event, {super.key});

  final Meetup event;

  @override
  Widget build(BuildContext context) {
    final safety = context.watch<SafetyCubit>();
    final canReview = event.canReview(me, DateTime.now());
    final average = event.rating;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          average == null
              ? 'How was it?'
              : '${average.toStringAsFixed(1)} from ${event.reviews.length} '
                    '${event.reviews.length == 1 ? 'review' : 'reviews'}',
        ),
        if (canReview)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              onTap: () => context.sheet<void>((_) => ReviewSheet(event)),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'You were there. Leave a review for the host.',
                      style: context.text.bodyMedium,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const RatingStars(0, size: 22),
                ],
              ),
            ),
          ),
        for (final review in event.reviews)
          if (!safety.isBlocked(review.by))
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Avatar(context.nameOf(review.by), size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          spacing: 8,
                          children: [
                            Flexible(
                              child: Text(
                                review.by == me
                                    ? 'You'
                                    : context.nameOf(review.by),
                                style: context.text.titleSmall,
                              ),
                            ),
                            RatingStars(review.stars.toDouble(), size: 15),
                          ],
                        ),
                        if (review.text.isNotEmpty)
                          Text(review.text, style: context.text.bodyMedium),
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

class ReviewSheet extends StatefulWidget {
  const ReviewSheet(this.event, {super.key});

  final Meetup event;

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  final _text = TextEditingController();
  int _stars = 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(widget.event.title, style: context.text.titleLarge),
      const SizedBox(height: 16),
      Center(
        child: RatingStars(
          _stars.toDouble(),
          size: 44,
          onChanged: (v) => setState(() => _stars = v),
        ),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _text,
        minLines: 2,
        maxLines: 5,
        maxLength: 200,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'What stood out? (optional)',
          alignLabelWithHint: true,
        ),
      ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: _stars == 0
            ? null
            : () {
                context.read<EventsCubit>().review(
                  widget.event.id,
                  _stars,
                  _text.text,
                );
                context.pop();
              },
        child: const Text('Post review'),
      ),
    ],
  );
}
