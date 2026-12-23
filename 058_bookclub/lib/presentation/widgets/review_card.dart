import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';

/// Star rating with an optional written review, edited in place.
class ReviewCard extends StatefulWidget {
  const ReviewCard({super.key, required this.book, required this.entry});

  final Book book;
  final ShelfEntry entry;

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard> {
  late final _text = TextEditingController(text: widget.entry.review);
  bool _isEditing = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _update(ShelfEntry entry) =>
      context.read<CollectionCubit<ShelfEntry>>().update(entry);

  void _save() {
    _update(widget.entry.copyWith(review: _text.text.trim()));
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RatingStars(
                entry.rating.toDouble(),
                size: 34,
                onChanged: (stars) => _update(
                  entry.copyWith(rating: stars == entry.rating ? 0 : stars),
                ),
              ),
              const Spacer(),
              if (!_isEditing)
                TextButton(
                  onPressed: () => setState(() => _isEditing = true),
                  child: Text(entry.review.isEmpty ? 'Write' : 'Edit'),
                ),
            ],
          ),
          if (_isEditing) ...[
            const SizedBox(height: Gap.md),
            TextField(
              controller: _text,
              autofocus: true,
              minLines: 3,
              maxLines: 8,
              maxLength: 800,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'What will you remember?',
              ),
            ),
            const SizedBox(height: Gap.sm),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: _save, child: const Text('Save')),
            ),
          ] else if (entry.review.isNotEmpty) ...[
            const SizedBox(height: Gap.sm),
            Text(
              entry.review,
              style: context.text.bodyLarge?.copyWith(height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}
