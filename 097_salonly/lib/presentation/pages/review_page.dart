import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/visit.dart';
import '../salon.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key, required this.visit, this.review});

  final Visit visit;
  final Review? review;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late int _stars = widget.review?.stars ?? 0;
  late final _text = TextEditingController(text: widget.review?.text);

  static const _words = [
    'Tap a star',
    'Not for me',
    'Could be better',
    'Good',
    'Really good',
    'Wonderful',
  ];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final review = Review(
      id: widget.review?.id ?? newId(),
      artistId: widget.visit.artistId,
      clientId: meId,
      visitId: widget.visit.id,
      serviceName: widget.visit.title,
      stars: _stars,
      text: _text.text.trim(),
      at: DateTime.now(),
    );
    final cubit = context.read<CollectionCubit<Review>>();
    widget.review == null ? cubit.add(review) : cubit.update(review);
    context
      ..pop<void>()
      ..toast('Thank you for your review');
  }

  @override
  Widget build(BuildContext context) {
    final artist = Salon.watch(context).artistName(widget.visit.artistId);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your review'),
        actions: [
          if (widget.review != null)
            IconButton(
              tooltip: 'Delete review',
              onPressed: () => context
                ..removeWithUndo<Review>(widget.review!, 'Review deleted')
                ..pop<void>(),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: Avatar(artist, size: 88)),
          const SizedBox(height: Gap.lg),
          Text(
            '${widget.visit.title} with $artist',
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          const SizedBox(height: Gap.xl),
          Center(
            child: RatingStars(
              _stars.toDouble(),
              size: 48,
              onChanged: (s) => setState(() => _stars = s),
            ),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            _words[_stars],
            textAlign: TextAlign.center,
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: Gap.xl),
          TextField(
            controller: _text,
            minLines: 4,
            maxLines: 8,
            maxLength: 400,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'What should others know? (optional)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: Gap.sm),
          FilledButton(
            onPressed: _stars == 0 ? null : _save,
            child: const Text('Publish review'),
          ),
        ],
      ),
    );
  }
}
