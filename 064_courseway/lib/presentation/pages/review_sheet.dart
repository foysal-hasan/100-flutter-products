import 'package:courseway/core/core.dart';

import '../../domain/community.dart';
import '../learn_context.dart';

/// Writes, edits or deletes the learner's review.
class ReviewSheet extends StatefulWidget {
  const ReviewSheet({super.key, required this.courseId, this.review});

  final String courseId;
  final Review? review;

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  late final _text = TextEditingController(text: widget.review?.text);
  late int _rating = widget.review?.rating ?? 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final reviews = context.read<CollectionCubit<Review>>();
    final review = Review(
      id: widget.review?.id ?? newId(),
      courseId: widget.courseId,
      author: context.userName,
      rating: _rating,
      text: _text.text.trim(),
      at: DateTime.now(),
    );
    widget.review == null ? reviews.add(review) : reviews.update(review);
    context.pop<void>();
  }

  void _delete() {
    context.read<CollectionCubit<Review>>().remove(widget.review!.id);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: Text('Your review', style: context.text.titleLarge)),
          if (widget.review != null)
            IconButton(
              tooltip: 'Delete review',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Center(
        child: RatingStars(
          _rating.toDouble(),
          size: 44,
          onChanged: (stars) => setState(() => _rating = stars),
        ),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _text,
        minLines: 3,
        maxLines: 5,
        maxLength: 300,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'What helped you? What was missing?',
        ),
      ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: _rating == 0 ? null : _save,
        child: Text(_rating == 0 ? 'Choose a rating' : 'Publish review'),
      ),
    ],
  );
}
