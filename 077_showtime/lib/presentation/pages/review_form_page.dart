import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../widgets/office_view.dart';
import '../widgets/poster.dart';

/// Creates or edits the user's review of a film.
class ReviewFormPage extends StatefulWidget {
  const ReviewFormPage({super.key, required this.movieId});

  final String movieId;

  @override
  State<ReviewFormPage> createState() => _ReviewFormPageState();
}

class _ReviewFormPageState extends State<ReviewFormPage> {
  late final Review? _existing = context
      .read<CollectionCubit<Review>>()
      .items
      .where((r) => r.isMine && r.movieId == widget.movieId)
      .firstOrNull;
  late final _text = TextEditingController(text: _existing?.text);
  late int _stars = _existing?.stars ?? 0;
  late bool _hasSpoilers = _existing?.hasSpoilers ?? false;

  static const _words = ['', 'Skip it', 'So-so', 'Good', 'Great', 'Unmissable'];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final reviews = context.read<CollectionCubit<Review>>();
    final review = Review(
      id: _existing?.id ?? newId(),
      movieId: widget.movieId,
      author: context.read<AccountCubit>().state.user?.name ?? 'You',
      stars: _stars,
      text: _text.text.trim(),
      createdAt: DateTime.now(),
      isMine: true,
      hasSpoilers: _hasSpoilers,
    );
    _existing == null ? reviews.add(review) : reviews.update(review);
    context
      ..pop<void>()
      ..toast('Review saved');
  }

  void _delete() {
    final reviews = context.read<CollectionCubit<Review>>()
      ..remove(_existing!.id);
    context
      ..undoable('Review deleted', () => reviews.add(_existing))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final movie = context.watchOffice().movie(widget.movieId);
    return Scaffold(
      appBar: AppBar(
        title: Text(_existing == null ? 'Write a review' : 'Edit review'),
        actions: [
          if (_existing != null)
            IconButton(
              tooltip: 'Delete review',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          if (movie != null) ...[
            Center(
              child: SizedBox(
                width: 130,
                height: 190,
                child: Poster(movie: movie, radius: 18),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              movie.title,
              textAlign: TextAlign.center,
              style: context.text.titleLarge,
            ),
          ],
          const SizedBox(height: 14),
          Center(
            child: RatingStars(
              _stars.toDouble(),
              size: 48,
              onChanged: (stars) => setState(() => _stars = stars),
            ),
          ),
          Text(
            _stars == 0 ? 'Tap a star to rate' : _words[_stars],
            textAlign: TextAlign.center,
            style: context.text.titleSmall?.copyWith(color: context.amber),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _text,
            maxLines: 5,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'What stayed with you? (optional)',
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Contains spoilers'),
            value: _hasSpoilers,
            onChanged: (v) => setState(() => _hasSpoilers = v),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _stars == 0 ? null : _save,
            child: const Text('Post review'),
          ),
        ],
      ),
    );
  }
}
