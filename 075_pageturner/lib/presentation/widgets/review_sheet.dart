import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../library_context.dart';

/// The reader's own rating and review.
class ReviewSheet extends StatefulWidget {
  const ReviewSheet(this.book, {super.key});

  final Book book;

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  late final _text = TextEditingController(text: widget.book.review);
  late int _stars = widget.book.stars;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    context.store<Book>().update(
      widget.book.copyWith(stars: _stars, review: _text.text.trim()),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Your review', style: context.text.titleLarge),
      const SizedBox(height: Gap.lg),
      Center(
        child: RatingStars(
          _stars.toDouble(),
          size: 42,
          onChanged: (s) => setState(() => _stars = s),
        ),
      ),
      const SizedBox(height: Gap.lg),
      TextField(
        controller: _text,
        minLines: 3,
        maxLines: 6,
        maxLength: 400,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'What would you tell a friend about it?',
        ),
      ),
      const SizedBox(height: Gap.sm),
      FilledButton(
        onPressed: _stars == 0 ? null : _save,
        child: Text(_stars == 0 ? 'Choose a rating' : 'Save review'),
      ),
    ],
  );
}
